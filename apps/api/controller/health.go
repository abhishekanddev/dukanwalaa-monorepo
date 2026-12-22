package controller

import (
	"context"
	"time"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/gofiber/fiber/v2"
)

// Basic health check
func HealthCheck(c *fiber.Ctx) error {
	return c.JSON(fiber.Map{
		"status": "healthy",
		"time":   time.Now().Format(time.RFC3339),
	})
}

// Detailed health check that verifies PostgreSQL and Firebase connections
func DetailedHealthCheck(c *fiber.Ctx) error {
	health := fiber.Map{
		"status":    "healthy",
		"timestamp": time.Now().Format(time.RFC3339),
		"services":  make(map[string]interface{}),
	}

	services := make(map[string]interface{})

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	dbStatus := "healthy"
	dbError := ""

	pool := initializers.InitPostgres()
	if pool == nil {
		dbStatus = "unhealthy"
		dbError = "PostgreSQL pool not initialized (check DATABASE_URL / POSTGRES_URL)"
	} else if err := pool.Ping(ctx); err != nil {
		dbStatus = "unhealthy"
		dbError = err.Error()
	}

	services["postgres"] = fiber.Map{
		"status": dbStatus,
		"error":  dbError,
	}

	firebaseStatus := "healthy"
	firebaseError := ""

	if initializers.FirebaseApp == nil {
		firebaseStatus = "unhealthy"
		firebaseError = "Firebase app not initialized"
	}

	services["firebase"] = fiber.Map{
		"status": firebaseStatus,
		"error":  firebaseError,
	}

	services["uptime"] = time.Since(time.Now()).String()
	health["services"] = services

	if dbStatus == "unhealthy" || firebaseStatus == "unhealthy" {
		health["status"] = "unhealthy"
		return c.Status(fiber.StatusServiceUnavailable).JSON(health)
	}

	return c.JSON(health)
}
