package routes

import (
	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/gofiber/fiber/v2"
)

func SetupProductRoutes(router fiber.Router) {
	router.Get("/id/:productId", controller.GetProductByID)                                         // Retrieve a product by its ID
	router.Get("/search/:vendorId/:name", middleware.Authenticate, controller.SearchProductsByName) // Search products by name
	router.Get("/list", middleware.Authenticate, controller.FetchProductListByCustomer)             // Get product list with pagination and filters
	router.Post("/bulk", middleware.Authenticate, controller.GetProductsByIDs)                      // Retrieve multiple products by their IDs

	//Vendor
	router.Post("/", middleware.Authenticate, controller.CreateProduct) // Create product
	router.Get("/list/vendor", middleware.Authenticate, controller.FetchProductListByVendor)
	router.Put("/", middleware.Authenticate, controller.UpdateProduct)                                // Update product
	router.Delete("/bulkDelete", middleware.Authenticate, controller.BulkDeleteProduct)               // Delete multiple products
	router.Delete("/:id", middleware.Authenticate, controller.DeleteProduct)                          // Delete  product
	router.Post("/addBulkProducts", middleware.Authenticate, controller.AddBulkProduct)               // Add multiple products
	router.Put("/updateStatus", middleware.Authenticate, controller.ModifyProductStatus)              //Update Product Status
	router.Put("/updateProductsCategory", middleware.Authenticate, controller.UpdateProductsCategory) //Update Products Category
	router.Get("/all", middleware.Authenticate, controller.GetAllProducts)                            //Get Product Category
	router.Get("/uniqueProduct", middleware.Authenticate, controller.GetAllUniqueProducts)                            //Get Product Category

}
