package utils

import (
	"github.com/dukannwalaa/customer-api/models"
	"github.com/gofiber/fiber/v2"
)

// SendResponse sends a standardized JSON response
func SendResponse(c *fiber.Ctx, status bool, message string, data interface{}, code int) error {
	c.Status(code) // Set the HTTP status code

	response := models.APIResponse{
		Status:  status,
		Message: message,
		Data:    data,
	}
	return c.JSON(response) // Send the JSON response
}
