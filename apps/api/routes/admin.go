package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

// AuthRoutes sets up the authentication routes
func AdminRoutes(router fiber.Router) {

	router.Get("/vendors", middleware.Admin, controller.FetchAllVendors)
	router.Get("/customers", middleware.Admin, controller.FetchAllCustomers)
	router.Get("/dashboard", middleware.Admin, controller.AdminDashboardSummary)
}
