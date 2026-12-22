package middleware

import (
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/gofiber/fiber/v2"
	"github.com/juju/ratelimit"
)

func RateLimitMiddleware(rl *ratelimit.Bucket) fiber.Handler {
	return func(c *fiber.Ctx) error {
		// Check available tokens
		availableTokens := rl.Take(1)
		// Log the available tokens after taking one
		logger.LogInfo("Tokens available after request", map[string]interface{}{
			"availableTokens": availableTokens,
		})
		if availableTokens == 0 {
			return c.Status(fiber.StatusTooManyRequests).JSON(fiber.Map{
				"error": "Too many requests, please try again later.",
			})
		}

		// Log the available tokens after taking one
		logger.LogInfo("Tokens available after request", map[string]interface{}{
			"availableTokens": availableTokens,
		})

		// Proceed with the request
		return c.Next()
	}
}
