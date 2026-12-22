package utils

import (
	"errors"
	"os"
	"strings"

	"github.com/dukannwalaa/customer-api/logger"
	"github.com/gofiber/fiber/v2"
	"github.com/golang-jwt/jwt/v4"
)

// ExtractToken extracts the token from the Authorization header
func ExtractToken(authHeader string) string {
	parts := strings.Split(authHeader, " ")
	if len(parts) != 2 || parts[0] != "Bearer" {
		// Invalid authorization header format
		return ""
	}
	return parts[1]
}

// GetUser IdFromToken extracts the user ID from the JWT token in the context
func GetUserIdFromToken(ctx *fiber.Ctx) (string, error) {
	// Extract the token string from the Authorization header
	tokenString := ExtractToken(ctx.Get("Authorization"))
	if tokenString == "" {
		logger.LogError("Authorization header missing or invalid", nil) // Log the error
		return "", errors.New("authorization header missing or invalid")
	}

	// Parse the token
	claims := jwt.MapClaims{}
	token, err := jwt.ParseWithClaims(tokenString, claims, func(token *jwt.Token) (interface{}, error) {
		return []byte(os.Getenv("JWT_SECRET_KEY")), nil
	})

	if err != nil {
		logger.LogError("Failed to parse token: "+err.Error(), err) // Log the error
		return "", errors.New("failed to parse token: " + err.Error())
	}

	// Validate the token and extract claims
	if claims, ok := token.Claims.(jwt.MapClaims); ok && token.Valid {
		userId, ok := claims["id"].(string)
		if !ok || userId == "" {
			logger.LogError("User  ID not found or invalid in token", nil) // Log the error
			return "", errors.New("user ID not found or invalid in token")
		}

		// Successfully extracted User ID
		logger.LogInfo("Successfully extracted user ID: " + userId) // Log success
		return userId, nil
	}

	// Invalid token or claims
	logger.LogError("Invalid token or claims", nil) // Log the error
	return "", errors.New("invalid token or claims")
}
