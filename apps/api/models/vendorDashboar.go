package models

type VendorDashboard struct {
	TotalSale             float64         `json:"total_sale,omitempty"`              // Total revenue generated
	TotalOrders           int32           `json:"total_orders,omitempty"`            // Total number of orders
	CurrentMonthSale      float64         `json:"current_month_sale,omitempty"`      // Sales in the current month
	CurrentMonthOrders    int32           `json:"current_month_orders,omitempty"`    // Orders in the current month
	NewOrderCount         int32           `json:"new_order_count,omitempty"`         // New orders awaiting confirmation
	NewOrdersWorth        float64         `json:"new_orders_worth,omitempty"`        // New orders awaiting confirmation
	InProcessOrders       int32           `json:"in_process_orders,omitempty"`       // Orders in progress or out for delivery
	InProcessOrdersWorth  float64         `json:"in_process_orders_worth,omitempty"` // Orders in progress or out for delivery
	PendingOrders         int32           `json:"pending_orders,omitempty"`          // Total pending orders
	RefundsAndReturns     int32           `json:"refunds_and_returns,omitempty"`     // Total refunds or returns
	TotalCustomers        int32           `json:"total_customers,omitempty"`         // Total number of unique customers
	TotalCategories       int32           `json:"total_categories,omitempty"`        // Total categories available
	TotalProducts         int32           `json:"total_products,omitempty"`          // Total products available
	LowStockProducts      []ProductStats  `json:"low_stock_products,omitempty"`      // Products with low stock levels
	InventoryLevels       *InventoryStats `json:"inventory_levels,omitempty"`        // Summary of inventory levels
	SalesByCategory       []CategorySales `json:"sales_by_category,omitempty"`       // Sales breakdown by category
	AverageOrderValue     float64         `json:"average_order_value,omitempty"`     // Average value per order
	SalesGrowthRate       float64         `json:"sales_growth_rate,omitempty"`       // Percentage increase in sales over a period
	CustomerRetentionRate float64         `json:"customer_retention_rate,omitempty"` // Percentage of returning customers
	// CustomerFeedback    CustomerRating  `json:"customer_feedback,omitempty"`      // Average rating and reviews
	TopSellingProducts   []ProductStats `json:"top_selling_products,omitempty"`   // Top-selling products
	OrderFulfillmentRate float64        `json:"order_fulfillment_rate,omitempty"` // Percentage of successful deliveries
	TimeToFulfillOrders  float64        `json:"time_to_fulfill_orders,omitempty"` // Average time to complete orders (in hours)
	TotalDiscountsGiven  float64        `json:"total_discounts_given,omitempty"`  // Discounts applied
	ActivePromotions     int32          `json:"active_promotions,omitempty"`      // Active discount campaigns
	AbandonedOrders      int32          `json:"abandoned_orders,omitempty"`       // Unfinished orders
	VendorWalletBalance  float64        `json:"vendor_wallet_balance,omitempty"`  // Wallet balance for vendor
	SupportTickets       int32          `json:"support_tickets,omitempty"`        // Open support issues
}

type InventoryStats struct {
	LowStockProductsCount   int `json:"low_stock_products_count,omitempty"`    // Number of products low on stock
	OutOfStockProductsCount int `json:"out_of_stock_products_count,omitempty"` // Number of out-of-stock products
}

type CategorySales struct {
	CategoryID   string  `json:"category_id"`
	CategoryName string  `json:"category_name"`
	Sales        float64 `json:"sales,omitempty"`
}

type ProductStats struct {
	ProductID    string `json:"product_id"`
	ProductName  string `json:"product_name"`
	StockLevel   int    `json:"stock_level,omitempty"`   // Current stock level
	ReorderLevel int    `json:"reorder_level,omitempty"` // Suggested reorder threshold
}

// FetchVendorDashboard retrieves the vendor dashboard data
// func FetchVendorDashboard(c *fiber.Ctx) error {
// 	var dashboard models.VendorDashboard

// 	// Query to get total sales and total orders
// 	err := initializers.OrderCollection().Aggregate(c.Context(), mongo.Pipeline{
// 		{{"$group", bson.M{
// 			"_id": nil,
// 			"total_sales": bson.M{"$sum": "$total"},
// 			"total_orders": bson.M{"$count": bson.M{}},
// 		}}},
// 	}).One(&dashboard)
// 	if err != nil {
// 		logger.LogError("Error fetching total sales and orders", err)
// 		return utils.SendResponse(c, false, "Error fetching dashboard data", nil, fiber.StatusInternalServerError)
// 	}

// 	// Query to get current month sales and orders
// 	currentMonth := time.Now().Month()
// 	err = initializers.OrderCollection().Aggregate(c.Context(), mongo.Pipeline{
// 		{{"$match", bson.M{"month": currentMonth}}},
// 		{{"$group", bson.M{
// 			"_id": nil,
// 			"current_month_sales": bson.M{"$sum": "$total"},
// 			"current_month_orders": bson.M{"$count": bson.M{}},
// 		}}},
// 	}).One(&dashboard)
// 	if err != nil {
// 		logger.LogError("Error fetching current month sales and orders", err)
// 		return utils.SendResponse(c, false, "Error fetching dashboard data", nil, fiber.StatusInternalServerError)
// 	}

// 	// Additional queries to populate other fields in the dashboard
// 	// ...

// 	// Return the populated dashboard
// 	return utils.SendResponse(c, true, "Dashboard data retrieved successfully", dashboard, fiber.StatusOK)
// }
