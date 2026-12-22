package routes

import (
	"github.com/gofiber/fiber/v2"
)

func Default(router *fiber.Group) {
	// Just to check server is running
	router.Get("/", func(ctx *fiber.Ctx) error {
		return ctx.JSON(fiber.Map{
			"message": "Server is running",
		})
	})
}
