package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

func NotificationRoute(router fiber.Router) {

	router.Post("/", middleware.Authenticate, controller.Notify)
	router.Post("/customer", middleware.Authenticate, controller.SendNotificationToCustomer)
	router.Post("/vendor", middleware.Authenticate, controller.SendNotificationToVendor)
	router.Post("/send-multiple-customers", controller.SendNotificationToMultipleCustomers)

}
