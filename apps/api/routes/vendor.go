package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

// AuthRoutes sets up the authentication routes
func VendorRoutes(router fiber.Router) {

	//Vendor Auth
	router.Post("/sendotp/:mobile", controller.VendorSendOtp)
	router.Post("/resendotp", controller.VendorResendOtp)
	router.Post("/verifyotp", controller.VendorVerifyOtp)
	router.Post("/google-login", controller.VendorLoginWithGoogle)
	router.Get("/account", middleware.Authenticate, controller.FetchVendorAccount)

	router.Post("/nearbyVendors", middleware.Authenticate, controller.GetNearbyVendors)
	router.Get("/dashboard", middleware.Authenticate, controller.FetchVendorDashboard)
	router.Get("/nearbyVendors/:pincode", middleware.Authenticate, controller.GetNearbyVendorsByPincode)
	router.Get("/:id", middleware.Authenticate, controller.GetVendorByID)
	router.Post("/updateStoreStatus", middleware.Authenticate, controller.UpdateStoreStatus)

	router.Get("/customers/by-pincode", middleware.Authenticate, controller.GetCustomersByVendor)
}
