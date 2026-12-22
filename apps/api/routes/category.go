package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

func SetupCategoryRoutes(router fiber.Router) {
	router.Post("/", middleware.Authenticate, controller.CreateCategory)
	router.Put("/:categoryId", middleware.Authenticate, controller.UpdateCategory)
	router.Get("/:vendorId", middleware.Authenticate, controller.GetCategory)
	router.Delete("/:categoryId", middleware.Authenticate, controller.DeleteCategory)
}
