package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/gofiber/fiber/v2"
)

func SetupHealthRoutes(router fiber.Router) {
	router.Get("health", controller.HealthCheck)
	router.Get("healthcheck", controller.HealthCheck)
	router.Get("health/detailed", controller.DetailedHealthCheck)
}
