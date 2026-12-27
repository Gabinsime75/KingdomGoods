package middleware

import (
	"context"
	"errors"
	"net/http"
	"slices"
	"strings"
	"time"

	"github.com/coreos/go-oidc/v3/oidc"
	"github.com/gofiber/fiber/v2"
	"github.com/shopverse/backend/internal/database"
	"gorm.io/gorm"
)

func cognitoProtected(issuer, clientID string) fiber.Handler {
	if issuer == "" || clientID == "" {
		return func(c *fiber.Ctx) error {
			return c.SendStatus(fiber.StatusServiceUnavailable)
		}
	}

	keyContext := oidc.ClientContext(context.Background(), &http.Client{
		Timeout: 5 * time.Second,
	})
	keys := oidc.NewRemoteKeySet(keyContext, issuer+"/.well-known/jwks.json")
	verifier := oidc.NewVerifier(issuer, keys, &oidc.Config{
		SupportedSigningAlgs: []string{oidc.RS256},
		SkipClientIDCheck:    true, // Cognito access tokens use client_id.
	})

	return func(c *fiber.Ctx) error {
		parts := strings.Fields(c.Get("Authorization"))
		if len(parts) != 2 || !strings.EqualFold(parts[0], "Bearer") {
			return c.SendStatus(fiber.StatusUnauthorized)
		}

		ctx, cancel := context.WithTimeout(c.UserContext(), 5*time.Second)
		defer cancel()

		token, err := verifier.Verify(ctx, parts[1])
		if err != nil || token.Subject == "" {
			return c.SendStatus(fiber.StatusUnauthorized)
		}

		var claims struct {
			TokenUse string   `json:"token_use"`
			ClientID string   `json:"client_id"`
			Groups   []string `json:"cognito:groups"`
		}
		if err := token.Claims(&claims); err != nil ||
			claims.TokenUse != "access" || claims.ClientID != clientID {
			return c.SendStatus(fiber.StatusUnauthorized)
		}

		var user struct {
			ID    uint
			Email string
		}
		err = database.DB.WithContext(ctx).
			Table("customer_identities").
			Select("users.id, users.email").
			Joins("JOIN users ON users.id = customer_identities.user_id").
			Where("customer_identities.issuer = ? AND customer_identities.subject = ?",
				[]byte(token.Issuer), []byte(token.Subject)).
			Take(&user).Error
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return c.SendStatus(fiber.StatusForbidden)
		}
		if err != nil {
			return c.SendStatus(fiber.StatusServiceUnavailable)
		}

		c.Locals("userID", user.ID)
		c.Locals("email", user.Email)
		c.Locals("cognitoGroups", claims.Groups)
		return c.Next()
	}
}

func RequireStorefrontAdmin(c *fiber.Ctx) error {
	groups, _ := c.Locals("cognitoGroups").([]string)
	if !slices.Contains(groups, "storefront-admins") {
		return c.SendStatus(fiber.StatusForbidden)
	}
	return c.Next()
}
