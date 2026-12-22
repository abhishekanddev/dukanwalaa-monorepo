package middleware

import (
	"github.com/dukannwalaa/customer-api/logger" // Import your logger package
	"github.com/dukannwalaa/customer-api/utils"  // Import your utils package
	"github.com/gofiber/fiber/v2"
)

// ErrorHandlerMiddleware handles errors and panics in the application
func ErrorHandlerMiddleware() fiber.Handler {
	return func(c *fiber.Ctx) error {
		// Use a deferred function to recover from panics
		defer func() {
			if r := recover(); r != nil {
				// Log the panic
				logger.LogError("Panic recovered", nil) // You can log the panic details if needed

				// Return a standard error response
				c.Status(fiber.StatusInternalServerError)
				utils.SendResponse(c, false, "Internal server error", nil, fiber.StatusInternalServerError)
			}
		}()

		// Call the next handler in the chain
		err := c.Next()
		if err != nil {
			// Log the error only if it's not nil
			if err != nil {
				logger.LogError("Error occurred", err)
			}

			// Return a standard error response
			c.Status(fiber.StatusInternalServerError)
			return utils.SendResponse(c, false, "Internal server error", nil, fiber.StatusInternalServerError)
		}

		// Return nil if no error occurred
		return nil
	}
}
