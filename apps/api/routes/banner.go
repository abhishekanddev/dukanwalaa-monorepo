package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

func SetupBannerRoutes(router fiber.Router) {
	router.Post("/", middleware.Authenticate, controller.UpsertBanner)
	router.Get("/:vendorId", middleware.Authenticate, controller.GetBanner)
}
