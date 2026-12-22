package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

func SetupOrderRoute(router fiber.Router) {
	router.Post("/create", middleware.Authenticate, controller.CreateOrder)
	router.Post("/update", middleware.Authenticate, controller.UpdateOrderStatusByCustomer)
	router.Get("/list", middleware.Authenticate, controller.GetOrderListByCustomer)
	router.Get("/:orderId", middleware.Authenticate, controller.GetOrderDetail)
	router.Get("/:orderId/invoice", middleware.Authenticate, controller.GeneratePDFInvoice)
	router.Get("/:orderId/receipt", middleware.Authenticate, controller.GeneratePDFReceipt)

	//Vendor
	router.Post("/vendor/update", middleware.Authenticate, controller.UpdateOrderStatusByVendor)
	router.Get("/vendor/list", middleware.Authenticate, controller.GetOrderListByVendor)

	//admin
	router.Get("/admin/list", middleware.Admin, controller.GetOrderListByAdmin)
	router.Get("/admin/:orderId", middleware.Admin, controller.GetOrderDetailByAdmin)
	router.Post("/admin/update", middleware.Admin, controller.UpdateOrderStatusByAdmin)
	


}
