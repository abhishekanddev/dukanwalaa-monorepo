package controller

import (
	"context"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/dukannwalaa/customer-api/generate"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	otpless "github.com/otpless-tech/otpless-auth-sdk"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

func VendorSendOtp(c *fiber.Ctx) error {
	mobile := c.Params("mobile")

	// Validate mobile number
	if len(mobile) != 10 {
		logger.LogError("Invalid mobile number provided", nil)
		return utils.SendResponse(c, false, "Invalid mobile number", nil, fiber.StatusBadRequest)
	}

	var vendor models.Vendor
	errFind := initializers.VendorCollection().FindOne(c.Context(), bson.M{"mobile": mobile}).Decode(&vendor)
	if errFind != nil {
		if errFind == mongo.ErrNoDocuments {
			logger.LogError("No vendor found with this mobile number", errFind)
			return utils.SendResponse(c, false, "You are not a vendor", nil, fiber.StatusNoContent)
		}
		logger.LogError("Database error finding vendor", errFind)
		return utils.SendResponse(c, false, "Database error finding vendor", nil, fiber.StatusInternalServerError)
	}

	sendRequest := otpless.SendOTPRequest{
		PhoneNumber: "+91" + mobile,
	}

	result, err := otpless.SendOTP(sendRequest, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		logger.LogError("Failed to send OTP", err)
		return utils.SendResponse(c, false, "Failed to send OTP. Please try again later.", nil, fiber.StatusBadRequest)
	}

	logger.LogInfo("OTP sent successfully", map[string]interface{}{"result": result})
	return utils.SendResponse(c, true, "OTP sent successfully.", fiber.Map{
		"order_id": result.OrderID,
	}, fiber.StatusOK)
}

func VendorResendOtp(c *fiber.Ctx) error {
	var request struct {
		OrderID string `json:"orderId" validate:"required"`
	}
	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Error parsing request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, fiber.StatusBadRequest)
	}

	// Validate order id
	if request.OrderID == "" {
		logger.LogError("Invalid order id", nil)
		return utils.SendResponse(c, false, "Please provide orderId", nil, fiber.StatusBadRequest)
	}

	result, err := otpless.ResendOTP(request.OrderID, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		logger.LogError("Failed to send OTP", err)
		return utils.SendResponse(c, false, utils.ExtractForOTPLessError(err.Error()), nil, fiber.StatusBadRequest)
	}

	logger.LogInfo("OTP resent successfully", map[string]interface{}{"result": result})
	return utils.SendResponse(c, true, "OTP resent successfully.", fiber.Map{
		"order_id": result.OrderID,
	}, fiber.StatusOK)
}

func VendorVerifyOtp(c *fiber.Ctx) error {
	var loginRequest struct {
		OrderID   string `json:"orderId"`
		OTP       string `json:"otp"`
		Mobile    string `json:"mobile" binding:"required"`
		Reference string `json:"reference,omitempty"`
		FcmToken  string `json:"fcmToken,omitempty"`
	}

	if err := c.BodyParser(&loginRequest); err != nil {
		logger.LogError("Error parsing request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, fiber.StatusBadRequest)
	}

	if loginRequest.Mobile == "" || len(loginRequest.Mobile) != 10 || loginRequest.OTP == "" {
		return utils.SendResponse(c, false, "Mobile number and OTP are required", nil, fiber.StatusBadRequest)
	}

	verifyResponse, err := otpless.VerifyOTP(
		loginRequest.OrderID,
		loginRequest.OTP,
		"",
		"+91"+loginRequest.Mobile,
		os.Getenv("OTPLESS_ID"),
		os.Getenv("OTLESS_SEC"),
	)
	if err != nil {
		logger.LogError("Verification failed", err)
		return utils.SendResponse(c, false, utils.ExtractForOTPLessError(err.Error()), nil, fiber.StatusBadRequest)
	}

	if !verifyResponse.IsOTPVerified {
		errMsg := verifyResponse.Reason
		if verifyResponse.Reason == "Expired" || verifyResponse.Reason == "Link expired" {
			errMsg = "OTP verification timed out. Please resend again."
		}
		if verifyResponse.Reason == "Invalid Request" {
			errMsg = "Invalid OTP, please try again."
		}

		logger.LogError("Verification failed :-"+verifyResponse.Reason, err)
		return utils.SendResponse(c, false, errMsg, nil, fiber.StatusBadRequest)
	}

	logger.LogInfo("Verification response", map[string]interface{}{"response": verifyResponse})

	var vendor models.Vendor
	filter := bson.M{"mobile": loginRequest.Mobile}
	update := bson.M{
		"$set": bson.M{
			"updatedAt": time.Now().UnixMilli(),
		},
		"$setOnInsert": bson.M{
			"reference": loginRequest.Reference,
			"status":    "ACTIVE",
			"createdAt": time.Now().UnixMilli(),
		},
	}

	// Only update fcmToken if it's not empty
	if loginRequest.FcmToken != "" {
		update["$set"].(bson.M)["fcmToken"] = loginRequest.FcmToken
	}

	// Use findOneAndUpdate with upsert option
	opts := options.FindOneAndUpdate().SetUpsert(true).SetReturnDocument(options.After)
	err = initializers.VendorCollection().FindOneAndUpdate(c.Context(), filter, update, opts).Decode(&vendor)
	if err != nil {
		logger.LogError("Failed to upsert vendor", err)
		return utils.SendResponse(c, false, "Failed to create or update vendor", nil, fiber.StatusInternalServerError)
	}
	token, err := generate.TokenGeneratorfunc(vendor.ID)
	if err != nil {
		logger.LogError("Failed to generate token", err)
		return utils.SendResponse(c, false, "Failed to generate token", nil, fiber.StatusInternalServerError)
	}

	type ResponseData struct {
		Vendor interface{} `json:"vendor"`
		Token  string      `json:"token"`
	}

	res, _ := service.FilterNonEmptyFields(vendor)
	responseData := ResponseData{Vendor: res, Token: token}

	logger.LogInfo("User logged in", map[string]interface{}{"Name": vendor.BusinessName, "ID": vendor.ID})

	return utils.SendResponse(c, true, "Login successful", responseData, fiber.StatusOK)
}

func FetchVendorAccount(c *fiber.Ctx) error {

	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)

	}

	// Validate order id
	if id == "" {
		logger.LogError("Invalid id", nil)
		return utils.SendResponse(c, false, "Please provide id", nil, fiber.StatusBadRequest)
	}

	var vendor models.Vendor

	objID, _ := primitive.ObjectIDFromHex(id)
	// Query the vendors collection
	filter := bson.M{"_id": objID}
	err := initializers.VendorCollection().FindOne(c.Context(), filter).Decode(&vendor)
	if err == mongo.ErrNoDocuments {
		logger.LogError("No vendor found", err)
		return utils.SendResponse(c, false, "No vendor found", nil, fiber.StatusNoContent)
	}

	if err != nil {
		logger.LogError("Error fetching vendor", err)
		return utils.SendResponse(c, false, "Error fetching vendor", nil, fiber.StatusBadRequest)
	}

	logger.LogInfo("Vendors fetched successfully")
	return utils.SendResponse(c, true, "Vendor fetched successfully", vendor, fiber.StatusOK)

}

// GetNearbyVendors retrieves nearby vendors based on latitude and longitude
func GetNearbyVendors(c *fiber.Ctx) error {
	var req struct {
		Latitude  float64 `json:"latitude"`
		Longitude float64 `json:"longitude"`
	}

	// Parse the request body
	if err := c.BodyParser(&req); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)

	}

	// Log the request parameters
	logger.LogInfo("Fetching nearby vendors", map[string]interface{}{
		"latitude":  req.Latitude,
		"longitude": req.Longitude,
	})

	// Call the function to find nearby vendors
	vendors, err := FindNearbyVendorsLogic(req.Latitude, req.Longitude)
	if err != nil {
		logger.LogError("Failed to fetch vendors", err)
		return utils.SendResponse(c, false, "Failed to fetch vendors", nil, fiber.StatusBadRequest)
	}

	if len(vendors) == 0 {
		logger.LogInfo("No nearby vendors found")
		return utils.SendResponse(c, false, "No nearby vendors found", nil, fiber.StatusNoContent)
	}

	// Log the successful retrieval of vendors
	logger.LogInfo("Successfully fetched nearby vendors", map[string]interface{}{
		"vendorCount": len(vendors),
		"timestamp":   time.Now(),
	})

	//Send only ACTIVE vendors
	var activeVendors []models.Vendor
	for _, vendor := range vendors {
		if vendor.Status == "ACTIVE" {
			activeVendors = append(activeVendors, vendor)
		}
	}

	// Return the list of vendors
	return utils.SendResponse(c, true, "", activeVendors, fiber.StatusOK)
}

// GetNearbyVendorsByPincode retrieves vendors based on pincode
func GetNearbyVendorsByPincode(c *fiber.Ctx) error {
	pincode := c.Params("pincode")

	// Convert pincode string to int
	pincodeInt, err := strconv.Atoi(pincode)
	if err != nil {
		logger.LogError("Invalid pincode format", err)
		return utils.SendResponse(c, false, "Invalid pincode format", nil, fiber.StatusBadRequest)
	}

	// Log the request parameters
	logger.LogInfo("Fetching vendors by pincode", map[string]interface{}{
		"pincode": pincodeInt,
	})

	// Query vendors by pincode
	var vendors []models.Vendor
	filter := bson.M{"businessPinCode": pincodeInt}
	cursor, err := initializers.VendorCollection().Find(c.Context(), filter)
	if err != nil {
		logger.LogError("Error fetching vendors", err)
		return utils.SendResponse(c, false, "Error fetching vendors", nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	// Decode the cursor into vendors slice
	if err := cursor.All(c.Context(), &vendors); err != nil {
		logger.LogError("Error processing vendors data", err)
		return utils.SendResponse(c, false, "Error processing vendors data", nil, fiber.StatusInternalServerError)
	}

	if len(vendors) == 0 {
		logger.LogInfo("No vendors found in this pincode")
		return utils.SendResponse(c, false, "No vendors found in this pincode", nil, fiber.StatusNoContent)
	}

	// Create a slice to hold filtered vendor data
	var filteredVendors []interface{}

	// Filter out empty fields for each vendor
	for _, vendor := range vendors {
		filteredVendor, err := service.FilterNonEmptyFields(vendor)
		if err != nil {
			logger.LogError("Error filtering vendor fields", err)
			return utils.SendResponse(c, false, "Error processing vendor data", nil, fiber.StatusInternalServerError)
		}
		filteredVendors = append(filteredVendors, filteredVendor)
	}

	// Log successful retrieval
	logger.LogInfo("Successfully fetched vendors by pincode", map[string]interface{}{
		"vendorCount": len(vendors),
		"pincode":     pincodeInt,
		"timestamp":   time.Now(),
	})

	return utils.SendResponse(c, true, "Vendors fetched successfully", filteredVendors, fiber.StatusOK)
}

// FindNearbyVendorsLogic finds vendors within a certain distance from the given latitude and longitude
func FindNearbyVendorsLogic(lat, lng float64) ([]models.Vendor, error) {
	collection := initializers.VendorCollection()

	// MongoDB aggregation pipeline
	pipeline := mongo.Pipeline{
		{{
			Key: "$geoNear", Value: bson.D{
				{Key: "near", Value: bson.D{
					{Key: "type", Value: "Point"},
					{Key: "coordinates", Value: bson.A{lng, lat}},
				}},
				{Key: "distanceField", Value: "calculatedDistance"},
				{Key: "spherical", Value: true},
			},
		}},
		{{
			Key: "$match", Value: bson.D{
				{Key: "$expr", Value: bson.D{
					{Key: "$lte", Value: bson.A{"$calculatedDistance", "$delivery_radius"}},
				}},
			},
		}},
		{{
			Key: "$match", Value: bson.D{
				{Key: "status", Value: "ACTIVE"}, // Assuming 'status' is the field indicating active vendors
			},
		}},
	}

	// Execute the query
	cursor, err := collection.Aggregate(context.TODO(), pipeline)
	if err != nil {
		logger.LogError("Error executing aggregation pipeline", err)
		return nil, err
	}
	defer cursor.Close(context.TODO())

	var vendors []models.Vendor
	if err = cursor.All(context.TODO(), &vendors); err != nil {
		logger.LogError("Error decoding vendor data", err)
		return nil, err
	}

	// Log the number of vendors found
	logger.LogInfo("Vendors found", map[string]interface{}{
		"vendorCount": len(vendors),
	})

	return vendors, nil
}

// /////////////////////////////////////////////////////////////
func FetchVendorDashboard(c *fiber.Ctx) error {
	vendorID, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || vendorID == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	dashboard := models.VendorDashboard{
		TotalSale:             0,
		TotalOrders:           0,
		CurrentMonthSale:      0,
		CurrentMonthOrders:    0,
		NewOrderCount:         0,
		NewOrdersWorth:        0, // Added new field
		InProcessOrders:       0,
		InProcessOrdersWorth:  0, // Added new field
		PendingOrders:         0,
		RefundsAndReturns:     0,
		TotalCustomers:        0,
		TotalCategories:       0,
		TotalProducts:         0,
		AverageOrderValue:     0,
		SalesGrowthRate:       0,
		CustomerRetentionRate: 0,
		OrderFulfillmentRate:  0,
		TimeToFulfillOrders:   0,
		TotalDiscountsGiven:   0,
		ActivePromotions:      0,
		AbandonedOrders:       0,
		VendorWalletBalance:   0,
		SupportTickets:        0,
		LowStockProducts:      []models.ProductStats{},
		InventoryLevels: &models.InventoryStats{
			LowStockProductsCount:   0,
			OutOfStockProductsCount: 0,
		},
		SalesByCategory:    []models.CategorySales{},
		TopSellingProducts: []models.ProductStats{},
	}

	now := time.Now()
	startOfMonth := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, now.Location()).UnixMilli()

	pipeline := mongo.Pipeline{
		bson.D{
			{Key: "$match", Value: bson.D{
				{Key: "vendorId", Value: vendorID},
			}},
		},
		bson.D{
			{Key: "$facet", Value: bson.D{
				{Key: "orderMetrics", Value: bson.A{
					bson.D{{Key: "$group", Value: bson.D{
						{Key: "_id", Value: nil},
						{Key: "total_orders", Value: bson.D{{Key: "$sum", Value: 1}}},
						{Key: "total_sale", Value: bson.D{{Key: "$sum", Value: "$totalAmount"}}},
						{Key: "current_month_orders", Value: bson.D{
							{Key: "$sum", Value: bson.D{
								{Key: "$cond", Value: bson.A{
									bson.D{{Key: "$gte", Value: bson.A{"$createdAt", startOfMonth}}},
									1,
									0,
								}},
							}},
						}},
						{Key: "current_month_sale", Value: bson.D{
							{Key: "$sum", Value: bson.D{
								{Key: "$cond", Value: bson.A{
									bson.D{{Key: "$gte", Value: bson.A{"$createdAt", startOfMonth}}},
									"$totalAmount",
									0,
								}},
							}},
						}},
						{Key: "new_orders", Value: bson.D{
							{Key: "$sum", Value: bson.D{
								{Key: "$cond", Value: bson.A{
									bson.D{{Key: "$eq", Value: bson.A{"$orderStatus", "AWAITING_CONFIRMATION"}}},
									1,
									0,
								}},
							}},
						}},
						{Key: "new_orders_worth", Value: bson.D{
							{Key: "$sum", Value: bson.D{
								{Key: "$cond", Value: bson.A{
									bson.D{{Key: "$eq", Value: bson.A{"$orderStatus", "AWAITING_CONFIRMATION"}}},
									"$totalAmount",
									0,
								}},
							}},
						}},
						{Key: "in_process", Value: bson.D{
							{Key: "$sum", Value: bson.D{
								{Key: "$cond", Value: bson.A{
									bson.D{{Key: "$in", Value: bson.A{"$orderStatus", bson.A{"IN_PROGRESS", "OUT_FOR_DELIVERY"}}}},
									1,
									0,
								}},
							}},
						}},
						{Key: "in_process_orders_worth", Value: bson.D{
							{Key: "$sum", Value: bson.D{
								{Key: "$cond", Value: bson.A{
									bson.D{{Key: "$in", Value: bson.A{"$orderStatus", bson.A{"IN_PROGRESS", "OUT_FOR_DELIVERY"}}}},
									"$totalAmount",
									0,
								}},
							}},
						}},
						{Key: "total_customers", Value: bson.D{
							{Key: "$addToSet", Value: "$customerId"},
						}},
					}}},
					bson.D{{Key: "$addFields", Value: bson.D{
						{Key: "total_customers", Value: bson.D{
							{Key: "$size", Value: "$total_customers"},
						}},
					}}},
				}},
			}},
		},
	}

	var results []bson.M
	cursor, err := initializers.OrderCollection().Aggregate(c.Context(), pipeline)
	if err != nil {
		logger.LogError("Error executing aggregation", err)
		return utils.SendResponse(c, false, "Error fetching dashboard data", nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	if err := cursor.All(c.Context(), &results); err != nil {
		logger.LogError("Error decoding results", err)
		return utils.SendResponse(c, false, "Error decoding dashboard data", nil, fiber.StatusInternalServerError)
	}

	if len(results) > 0 && len(results[0]["orderMetrics"].(primitive.A)) > 0 {
		metrics := results[0]["orderMetrics"].(primitive.A)[0].(primitive.M)

		if totalOrders, ok := metrics["total_orders"].(int32); ok {
			dashboard.TotalOrders = int32(totalOrders)
		}
		if totalSale, ok := metrics["total_sale"].(float64); ok {
			dashboard.TotalSale = totalSale
		}
		if currentMonthOrders, ok := metrics["current_month_orders"].(int32); ok {
			dashboard.CurrentMonthOrders = int32(currentMonthOrders)
		}
		if currentMonthSale, ok := metrics["current_month_sale"].(float64); ok {
			dashboard.CurrentMonthSale = currentMonthSale
		}
		if newOrders, ok := metrics["new_orders"].(int32); ok {
			dashboard.NewOrderCount = int32(newOrders)
		}
		if newOrdersWorth, ok := metrics["new_orders_worth"].(float64); ok {
			dashboard.NewOrdersWorth = newOrdersWorth
		}
		if inProcess, ok := metrics["in_process"].(int32); ok {
			dashboard.InProcessOrders = int32(inProcess)
		}
		if inProcessWorth, ok := metrics["in_process_orders_worth"].(float64); ok {
			dashboard.InProcessOrdersWorth = inProcessWorth
		}
		if totalCustomers, ok := metrics["total_customers"].(int32); ok {
			dashboard.TotalCustomers = int32(totalCustomers)
		}

		if dashboard.TotalOrders > 0 {
			dashboard.AverageOrderValue = dashboard.TotalSale / float64(dashboard.TotalOrders)
		}
	}

	logger.LogInfo("Dashboard data retrieved successfully", map[string]interface{}{
		"vendorID":  vendorID,
		"dashboard": dashboard,
	})

	return utils.SendResponse(c, true, "Dashboard data retrieved successfully", dashboard, fiber.StatusOK)
}

// GetVendorByID retrieves a vendor by ID
func GetVendorByID(c *fiber.Ctx) error {
	vendorID := c.Params("id")
	if vendorID == "" {
		logger.LogError("Vendor ID not found in context", nil)
		return utils.SendResponse(c, false, "Vendor ID not found in context", nil, fiber.StatusBadRequest)
	}

	objID, err := primitive.ObjectIDFromHex(vendorID)
	if err != nil {
		logger.LogError("Invalid vendor ID format", err)
		return utils.SendResponse(c, false, "Invalid vendor ID format", nil, fiber.StatusBadRequest)
	}

	var vendor models.Vendor
	filter := bson.M{"_id": objID}

	err = initializers.VendorCollection().FindOne(c.Context(), filter).Decode(&vendor)
	if err == mongo.ErrNoDocuments {
		logger.LogError("Vendor not found", err)
		return utils.SendResponse(c, false, "Vendor not found", nil, fiber.StatusNotFound)
	}
	if err != nil {
		logger.LogError("Error fetching vendor", err)
		return utils.SendResponse(c, false, "Error fetching vendor", nil, fiber.StatusInternalServerError)
	}

	logger.LogInfo("Vendor found", map[string]interface{}{"vendorID": vendorID})
	return utils.SendResponse(c, true, "Vendor found", vendor, fiber.StatusOK)
}

// ToggleStore handles opening/closing the vendor store
func UpdateStoreStatus(c *fiber.Ctx) error {

	vendorID, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || vendorID == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	var request struct {
		IsStoreOpen   bool   `json:"isStoreOpen"`
		ClosureReason string `json:"closureReason"`
	}

	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	objID, err := primitive.ObjectIDFromHex(vendorID)
	if err != nil {
		logger.LogError("Invalid vendor ID format", err)
		return utils.SendResponse(c, false, "Invalid vendor ID format", nil, fiber.StatusBadRequest)
	}

	update := bson.M{
		"$set": bson.M{
			"isStoreOpen":   request.IsStoreOpen,
			"closureReason": request.ClosureReason,
			"updatedAt":     time.Now().UnixMilli(),
		},
	}

	_, err = initializers.VendorCollection().UpdateOne(c.Context(), bson.M{"_id": objID}, update)
	if err != nil {
		logger.LogError("Failed to update store status", err)
		return utils.SendResponse(c, false, "Failed to update store status", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Store status updated successfully", nil, fiber.StatusOK)
}

// VendorLoginWithGoogle handles Google Sign-In authentication for vendors
func VendorLoginWithGoogle(c *fiber.Ctx) error {
	// Parse request body
	var requestBody struct {
		IDToken  string `json:"idToken" binding:"required"`
		FCMToken string `json:"fcmToken,omitempty"` // Optional FCM token for push notifications
	}

	if err := c.BodyParser(&requestBody); err != nil {
		logger.LogError("Error parsing request body", err)
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	// Verify the Google ID token
	ctx := context.Background()

	// Create a custom auth token verifier
	tokenVerifier := utils.NewGoogleTokenVerifier()
	tokenInfo, err := tokenVerifier.Verify(ctx, requestBody.IDToken)

	if err != nil {
		logger.LogError("Failed to verify Google token", err)
		errorMessage := "Failed to verify Google account"
		return utils.SendResponse(c, false, errorMessage, nil, fiber.StatusUnauthorized)
	}

	// Extract user information from the token
	email := tokenInfo.Email
	googleID := tokenInfo.Sub // This is the Google user ID

	// Use a default name if not provided in the token
	name := tokenInfo.Name
	if name == "" {
		// Try to extract a name from the email (part before @)
		if atIndex := strings.Index(email, "@"); atIndex > 0 {
			name = email[:atIndex]
		} else {
			name = "Vendor User" // Fallback name
		}
	}

	if email == "" {
		logger.LogError("Email not found in Google token", nil)
		return utils.SendResponse(c, false, "Email not found in Google account", nil, fiber.StatusBadRequest)
	}

	// Check if vendor exists with this email
	var vendor models.Vendor
	filter := bson.M{"email": email}
	err = initializers.VendorCollection().FindOne(ctx, filter).Decode(&vendor)

	if err == mongo.ErrNoDocuments {
		// Vendor doesn't exist with this email
		logger.LogInfo("No vendor account found with this email", map[string]interface{}{"email": email})
		return utils.SendResponse(c, false, "No vendor account found with this email. Please contact admin to create a vendor account.", nil, fiber.StatusNotFound)
	} else if err != nil {
		// Database error
		logger.LogError("Database error while checking for existing vendor", err)
		return utils.SendResponse(c, false, "Error checking vendor account", nil, fiber.StatusInternalServerError)
	}

	// Vendor exists, update Google ID if not set and FCM token if provided
	update := bson.M{
		"$set": bson.M{
			"google_id":   googleID,
			"auth_method": "google",
			"fcmToken":    requestBody.FCMToken, // Optional FCM token
			"updatedAt":   time.Now().UnixMilli(),
		},
	}

	_, err = initializers.VendorCollection().UpdateOne(ctx, filter, update)
	if err != nil {
		logger.LogError("Failed to update Google ID for existing vendor", err)
		// Continue anyway as this is not critical
	}

	// Generate JWT token and return success
	token, err := generate.TokenGeneratorfunc(vendor.ID)
	if err != nil {
		logger.LogError("Failed to generate token", err)
		return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
	}

	// Clean up the vendor struct by removing empty string fields
	res, _ := service.FilterNonEmptyFields(vendor)

	// Return success with token
	logger.LogInfo("Vendor logged in with Google", map[string]interface{}{"email": email, "ID": vendor.ID})
	return utils.SendResponse(c, true, "Login successful", fiber.Map{
		"vendor": res,
		"token":  token,
	}, fiber.StatusOK)
}

func GetCustomersByVendor(c *fiber.Ctx) error {
	vendorId, _ := utils.GetUserIdFromToken(c)
	if vendorId == "" {
		logger.LogError("Unauthorized access - vendorId missing from token", nil)
		return utils.SendResponse(c, false, "Unauthorized", nil, fiber.StatusUnauthorized)
	}

	vendor, err := utils.GetVendorByID(vendorId)
	if err != nil {
		logger.LogError("Vendor not found", err)
		return utils.SendResponse(c, false, "Vendor not found", nil, fiber.StatusNotFound)
	}

	postalCode := vendor.BusinessPinCode

	customers, err := service.GetCustomersByPostalCode(c.Context(), strconv.Itoa(postalCode))
	if err != nil {
		logger.LogError("Failed to fetch customers by postal code", err)
		return utils.SendResponse(c, false, "Failed to fetch customers", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Customers fetched successfully", customers, fiber.StatusOK)
}
