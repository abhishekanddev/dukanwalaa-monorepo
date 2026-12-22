package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

func SetupCouponRoutes(router fiber.Router) {
	router.Get("/{id}", middleware.Authenticate, controller.GetCouponByID)
	router.Post("/apply", middleware.Authenticate, controller.ApplyCoupon)
	router.Post("/create", middleware.Authenticate, controller.CreateCoupon)
	router.Put("/edit", middleware.Authenticate, controller.EditCoupon)
	router.Delete("/:id", middleware.Authenticate, controller.DeleteCoupon)

	//Vendor coupon routes
	router.Get("/vendor/:id", middleware.Authenticate, controller.GetVendorCoupons)

	// Get all coupons (admin only)
	// This route should be protected by admin middleware
	// router.Get("/all", middleware.Authenticate, middleware.Admin,controller.GetAllCoupons)
}
