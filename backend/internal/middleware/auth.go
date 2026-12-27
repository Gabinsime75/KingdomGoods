package middleware

import (
	"os"

	"github.com/gofiber/fiber/v2"
)

func Protected() fiber.Handler {
	return cognitoProtected(
		os.Getenv("COGNITO_ISSUER_URL"),
		os.Getenv("COGNITO_CLIENT_ID"),
	)
}
