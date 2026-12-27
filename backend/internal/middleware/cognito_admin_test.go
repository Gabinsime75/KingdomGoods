package middleware

import (
	"net/http/httptest"
	"testing"

	"github.com/gofiber/fiber/v2"
)

func TestRequireStorefrontAdmin(t *testing.T) {
	cases := []struct {
		name   string
		groups []string
		want   int
	}{
		{"customer without groups", nil, fiber.StatusForbidden},
		{"customer with another group", []string{"customers"}, fiber.StatusForbidden},
		{"storefront admin", []string{"storefront-admins"}, fiber.StatusNoContent},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			app := fiber.New()
			app.Post("/api/products/", func(c *fiber.Ctx) error {
				c.Locals("cognitoGroups", tc.groups)
				return c.Next()
			}, RequireStorefrontAdmin, func(c *fiber.Ctx) error {
				return c.SendStatus(fiber.StatusNoContent)
			})

			response, err := app.Test(httptest.NewRequest("POST", "/api/products/", nil))
			if err != nil {
				t.Fatal(err)
			}
			defer response.Body.Close()
			if response.StatusCode != tc.want {
				t.Fatalf("got status %d, want %d", response.StatusCode, tc.want)
			}
		})
	}
}
