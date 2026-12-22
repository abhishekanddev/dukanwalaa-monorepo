package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

func SetupDashboardRoutes(router fiber.Router) {
	router.Post("/", middleware.Authenticate, controller.CreateDashboard)                // Create a new dashboard
	router.Put("/", middleware.Authenticate, controller.UpdateDashboard)     // Update existing dashboard
	router.Get("/:vendorId", middleware.Authenticate, controller.GetDashboard)           // Get dashboard data
	router.Delete("/:dashbboardId", middleware.Authenticate, controller.DeleteDashboard) // Delete dashboard
}
