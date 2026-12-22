package controller

import (
	"context"
	"time"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/gofiber/fiber/v2"
	"go.mongodb.org/mongo-driver/bson"
)

// Basic health check
func HealthCheck(c *fiber.Ctx) error {
	return c.JSON(fiber.Map{
		"status": "healthy",
		"time":   time.Now().Format(time.RFC3339),
	})
}

// Detailed health check that verifies database and Firebase connections
func DetailedHealthCheck(c *fiber.Ctx) error {
	health := fiber.Map{
		"status":    "healthy",
		"timestamp": time.Now().Format(time.RFC3339),
		"services":  make(map[string]interface{}),
	}

	services := make(map[string]interface{})

	// Check MongoDB connection
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	mongoStatus := "healthy"
	mongoError := ""

	// Ping MongoDB
	mongoClient := initializers.InitMongoDB()
	if mongoClient == nil {
		mongoStatus = "unhealthy"
		mongoError = "MongoDB client not initialized (check MONGO_URI / network connectivity)"
	} else {
		err := mongoClient.Database("dw-database").RunCommand(ctx, bson.D{{Key: "ping", Value: 1}}).Err()
		if err != nil {
			mongoStatus = "unhealthy"
			mongoError = err.Error()
		}
	}

	services["mongodb"] = fiber.Map{
		"status": mongoStatus,
		"error":  mongoError,
	}

	// Check Firebase connection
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

	// Add uptime
	services["uptime"] = time.Since(time.Now()).String()

	health["services"] = services

	// Determine overall status
	if mongoStatus == "unhealthy" || firebaseStatus == "unhealthy" {
		health["status"] = "unhealthy"
		return c.Status(fiber.StatusServiceUnavailable).JSON(health)
	}

	return c.JSON(health)
}
