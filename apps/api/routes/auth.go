package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

// AuthRoutes sets up the authentication routes
func AuthRoutes(router fiber.Router) {

	//Customer Auth
	router.Get("/sendotp/:mobile", controller.SendOtpDeffered)
	router.Post("/sendotp", controller.SendOtp)
	router.Get("/resendotp/:orderId", controller.ResendOtp)
	router.Post("/verifyotp", controller.VerifyOtp)
	
	// Google Sign-In routes
	router.Post("/google/login", controller.LoginWithGoogle)
	router.Post("/google/update-mobile", controller.UpdateMobileForGoogle)
	
	router.Get("/account", middleware.Authenticate, controller.FetchAccount)
	router.Put("/account", middleware.Authenticate, controller.UpdateCustomer)
	router.Delete("/account", middleware.Authenticate, controller.DeleteAccount)

	router.Put("/address", middleware.Authenticate, controller.UpsertAddress)
	router.Get("/address", middleware.Authenticate, controller.FetchAddress)

	// Unified Customer + Seller account & role switching
	router.Get("/unified/profile", middleware.Authenticate, controller.GetUnifiedProfile)
	router.Post("/unified/switch-role", middleware.Authenticate, controller.SwitchUnifiedRole)
	router.Post("/unified/create-store", middleware.Authenticate, controller.CreateUnifiedStore)

	//Admin Auth
	router.Post("/admin/sendOtp", controller.SendAdminOtp)
	router.Post("/admin/verifyOtp", controller.VerifyAdminOtp)

}
