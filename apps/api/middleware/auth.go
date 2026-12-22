package middleware

import (
	"net/http"
	"os"
	"strings"

	"github.com/dgrijalva/jwt-go"
	"github.com/dukannwalaa/customer-api/logger" // Import your logger package
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
)

type Claims struct {
	ID string `json:"id"`
	jwt.StandardClaims
}

// Authenticate middleware to validate JWT token
func Authenticate(c *fiber.Ctx) error {
	tokenString := c.Get("Authorization")
	tokenString = utils.ExtractToken(tokenString)
	if tokenString == "" {
		logger.LogError("Token can not be empty", nil)
		return utils.SendResponse(c, false, "Token can not be empty", nil, http.StatusUnauthorized)
	}

	claims := &Claims{}
	_, err := jwt.ParseWithClaims(tokenString, claims, func(token *jwt.Token) (interface{}, error) {
		return []byte(os.Getenv("JWT_SECRET_KEY")), nil
	})

	if err != nil {
		if strings.Contains(err.Error(), "expired") {
			logger.LogError("Token is expired", err)
			return utils.SendResponse(c, false, "Token is expired", nil, http.StatusUnauthorized)
		} else {
			logger.LogError("Token is invalid", err)
			return utils.SendResponse(c, false, "Token is invalid", nil, http.StatusUnauthorized)
		}
	}

	c.Request().Header.Set("id", claims.ID)
	c.Next()
	return nil
}

// Admin middleware to check if the user is an admin
func Admin(c *fiber.Ctx) error {
	userID := c.Get("Authorization")
	if userID == "" {
		logger.LogError("User ID not found in request header", nil)
		return utils.SendResponse(c, false, "User ID not found", nil, http.StatusUnauthorized)
	}

	_, err := utils.GetAdminByID(userID)
	if err != nil {
		logger.LogError("user is not admin", err)
		return utils.SendResponse(c, false, "Error : User should be Admin to perform this action", nil, http.StatusInternalServerError)
	}

	c.Next()
	return nil
}
