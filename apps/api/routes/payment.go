package routes

import (
	"os"

	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/gofiber/fiber/v2"
)

func SetupPaymentRoutes(router fiber.Router) {

	// Razorpay Service Initialization
	razorpayService := service.NewRazorpayService(
		os.Getenv("RAZORPAY_KEY_ID"),
		os.Getenv("RAZORPAY_KEY_SECRET"),
		os.Getenv("RAZORPAY_WEBHOOK_SECRET"),
	)
	db := initializers.InitPostgres()
	paymentController := controller.NewPaymentController(razorpayService, db)

	router.Post("/create-order", middleware.Authenticate, paymentController.CreateOrderHandler)
	router.Post("/verify-payment", middleware.Authenticate, paymentController.VerifyPaymentHandler)
	router.Get("/list", middleware.Authenticate, paymentController.GetPaymentsHandler)
	router.Get("/:id", middleware.Authenticate, paymentController.GetPaymentByIDHandler)
	router.Post("/webhook", paymentController.RazorpayWebhook)
	router.Get("/webhookStatus/:orderId", paymentController.CheckWebhookStatus)


	// Razorpay Service Initialization
	razorpayTestService := service.NewRazorpayService(
		os.Getenv("RAZORPAY_KEY_ID_TEST"),
		os.Getenv("RAZORPAY_KEY_SECRET_TEST"),
		os.Getenv("RAZORPAY_WEBHOOK_SECRET_TEST"),
	)
	
	paymentTestController := controller.NewPaymentController(razorpayTestService, db)
	router.Post("/test/create-order", middleware.Authenticate, paymentTestController.CreateOrderHandler)
	router.Post("/test/verify-payment", middleware.Authenticate, paymentTestController.VerifyPaymentHandler)
	router.Post("/test/webhook", paymentTestController.RazorpayWebhook)
	router.Get("/test/webhookStatus/:orderId", paymentTestController.CheckWebhookStatus)
}
