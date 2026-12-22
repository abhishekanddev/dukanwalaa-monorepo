package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

// SetupFileRoutes sets up all the file related routes
func SetupFileRoutes(router fiber.Router) {

	router.Post("/:folderName", middleware.Authenticate, controller.UploadFile)
}
