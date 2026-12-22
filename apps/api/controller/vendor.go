package controller

import (
	"context"
	"errors"
	"math"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/generate"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5"
	otpless "github.com/otpless-tech/otpless-auth-sdk"
)

func VendorSendOtp(c *fiber.Ctx) error {
	mobile := c.Params("mobile")
	if len(mobile) != 10 {
		logger.LogError("Invalid mobile number provided", nil)
		return utils.SendResponse(c, false, "Invalid mobile number", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database error finding vendor", nil, fiber.StatusInternalServerError)
	}

	_, errFind := db.ScanVendor(pool.QueryRow(c.Context(), `SELECT `+db.VendorColumns+` FROM vendors WHERE mobile = $1 LIMIT 1`, mobile))
	if errFind != nil {
		if errors.Is(errFind, pgx.ErrNoRows) {
			logger.LogError("No vendor found with this mobile number", errFind)
			return utils.SendResponse(c, false, "You are not a vendor", nil, fiber.StatusNoContent)
		}
		logger.LogError("Database error finding vendor", errFind)
		return utils.SendResponse(c, false, "Database error finding vendor", nil, fiber.StatusInternalServerError)
	}

	sendRequest := otpless.SendOTPRequest{PhoneNumber: "+91" + mobile}
	result, err := otpless.SendOTP(sendRequest, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		logger.LogError("Failed to send OTP", err)
		return utils.SendResponse(c, false, "Failed to send OTP. Please try again later.", nil, fiber.StatusBadRequest)
	}

	logger.LogInfo("OTP sent successfully", map[string]interface{}{"result": result})
	return utils.SendResponse(c, true, "OTP sent successfully.", fiber.Map{"order_id": result.OrderID}, fiber.StatusOK)
}

func VendorResendOtp(c *fiber.Ctx) error {
	var request struct {
		OrderID string `json:"orderId" validate:"required"`
	}
	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Error parsing request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, fiber.StatusBadRequest)
	}
	if request.OrderID == "" {
		return utils.SendResponse(c, false, "Please provide orderId", nil, fiber.StatusBadRequest)
	}

	result, err := otpless.ResendOTP(request.OrderID, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		logger.LogError("Failed to send OTP", err)
		return utils.SendResponse(c, false, utils.ExtractForOTPLessError(err.Error()), nil, fiber.StatusBadRequest)
	}

	return utils.SendResponse(c, true, "OTP resent successfully.", fiber.Map{"order_id": result.OrderID}, fiber.StatusOK)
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
		return utils.SendResponse(c, false, errMsg, nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Failed to create or update vendor", nil, fiber.StatusInternalServerError)
	}

	now := time.Now().UnixMilli()
	vendor, err := db.ScanVendor(pool.QueryRow(c.Context(), `SELECT `+db.VendorColumns+` FROM vendors WHERE mobile = $1 LIMIT 1`, loginRequest.Mobile))
	if errors.Is(err, pgx.ErrNoRows) {
		vendor = models.Vendor{
			ID:        initializers.NewID(),
			Mobile:    loginRequest.Mobile,
			Reference: loginRequest.Reference,
			Status:    "ACTIVE",
			FcmToken:  loginRequest.FcmToken,
			CreatedAt: now,
			UpdatedAt: now,
		}
		_, err = pool.Exec(c.Context(),
			`INSERT INTO vendors (id, mobile, reference, status, fcm_token, created_at, updated_at)
			 VALUES ($1, $2, $3, $4, $5, $6, $7)`,
			vendor.ID, vendor.Mobile, vendor.Reference, vendor.Status, vendor.FcmToken, vendor.CreatedAt, vendor.UpdatedAt,
		)
	} else if err == nil {
		if loginRequest.FcmToken != "" {
			vendor.FcmToken = loginRequest.FcmToken
			_, err = pool.Exec(c.Context(), `UPDATE vendors SET fcm_token = $1, updated_at = $2 WHERE id = $3`, loginRequest.FcmToken, now, vendor.ID)
		} else {
			_, err = pool.Exec(c.Context(), `UPDATE vendors SET updated_at = $1 WHERE id = $2`, now, vendor.ID)
		}
		vendor.UpdatedAt = now
	}
	if err != nil {
		logger.LogError("Failed to upsert vendor", err)
		return utils.SendResponse(c, false, "Failed to create or update vendor", nil, fiber.StatusInternalServerError)
	}

	token, err := generate.TokenGeneratorfunc(vendor.ID)
	if err != nil {
		logger.LogError("Failed to generate token", err)
		return utils.SendResponse(c, false, "Failed to generate token", nil, fiber.StatusInternalServerError)
	}

	res, _ := service.FilterNonEmptyFields(vendor)
	return utils.SendResponse(c, true, "Login successful", fiber.Map{"vendor": res, "token": token}, fiber.StatusOK)
}

func FetchVendorAccount(c *fiber.Ctx) error {
	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error fetching vendor", nil, fiber.StatusBadRequest)
	}

	vendor, err := db.ScanVendor(pool.QueryRow(c.Context(), `SELECT `+db.VendorColumns+` FROM vendors WHERE id = $1`, id))
	if errors.Is(err, pgx.ErrNoRows) {
		return utils.SendResponse(c, false, "No vendor found", nil, fiber.StatusNoContent)
	}
	if err != nil {
		logger.LogError("Error fetching vendor", err)
		return utils.SendResponse(c, false, "Error fetching vendor", nil, fiber.StatusBadRequest)
	}

	return utils.SendResponse(c, true, "Vendor fetched successfully", vendor, fiber.StatusOK)
}

// GetNearbyVendors retrieves nearby vendors based on latitude and longitude
func GetNearbyVendors(c *fiber.Ctx) error {
	var req struct {
		Latitude  float64 `json:"latitude"`
		Longitude float64 `json:"longitude"`
	}
	if err := c.BodyParser(&req); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	vendors, err := FindNearbyVendorsLogic(req.Latitude, req.Longitude)
	if err != nil {
		logger.LogError("Failed to fetch vendors", err)
		return utils.SendResponse(c, false, "Failed to fetch vendors", nil, fiber.StatusBadRequest)
	}
	if len(vendors) == 0 {
		return utils.SendResponse(c, false, "No nearby vendors found", nil, fiber.StatusNoContent)
	}

	var activeVendors []models.Vendor
	for _, vendor := range vendors {
		if vendor.Status == "ACTIVE" {
			activeVendors = append(activeVendors, vendor)
		}
	}
	return utils.SendResponse(c, true, "", activeVendors, fiber.StatusOK)
}

// GetNearbyVendorsByPincode retrieves vendors based on pincode
func GetNearbyVendorsByPincode(c *fiber.Ctx) error {
	pincode := c.Params("pincode")
	pincodeInt, err := strconv.Atoi(pincode)
	if err != nil {
		logger.LogError("Invalid pincode format", err)
		return utils.SendResponse(c, false, "Invalid pincode format", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error fetching vendors", nil, fiber.StatusInternalServerError)
	}

	rows, err := pool.Query(c.Context(), `SELECT `+db.VendorColumns+` FROM vendors WHERE business_pincode = $1`, pincodeInt)
	if err != nil {
		logger.LogError("Error fetching vendors", err)
		return utils.SendResponse(c, false, "Error fetching vendors", nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	var vendors []models.Vendor
	for rows.Next() {
		v, err := db.ScanVendor(rows)
		if err != nil {
			logger.LogError("Error processing vendors data", err)
			return utils.SendResponse(c, false, "Error processing vendors data", nil, fiber.StatusInternalServerError)
		}
		vendors = append(vendors, v)
	}

	if len(vendors) == 0 {
		return utils.SendResponse(c, false, "No vendors found in this pincode", nil, fiber.StatusNoContent)
	}

	var filteredVendors []interface{}
	for _, vendor := range vendors {
		filteredVendor, err := service.FilterNonEmptyFields(vendor)
		if err != nil {
			return utils.SendResponse(c, false, "Error processing vendor data", nil, fiber.StatusInternalServerError)
		}
		filteredVendors = append(filteredVendors, filteredVendor)
	}
	return utils.SendResponse(c, true, "Vendors fetched successfully", filteredVendors, fiber.StatusOK)
}

func haversineMeters(lat1, lng1, lat2, lng2 float64) float64 {
	const earthRadiusMeters = 6371000.0
	toRad := func(deg float64) float64 { return deg * math.Pi / 180.0 }
	dLat := toRad(lat2 - lat1)
	dLng := toRad(lng2 - lng1)
	a := math.Sin(dLat/2)*math.Sin(dLat/2) +
		math.Cos(toRad(lat1))*math.Cos(toRad(lat2))*math.Sin(dLng/2)*math.Sin(dLng/2)
	c := 2 * math.Atan2(math.Sqrt(a), math.Sqrt(1-a))
	return earthRadiusMeters * c
}

// FindNearbyVendorsLogic finds active vendors within their delivery radius (spherical meters)
func FindNearbyVendorsLogic(lat, lng float64) ([]models.Vendor, error) {
	pool := initializers.GetDB()
	if pool == nil {
		return nil, errors.New("database not initialized")
	}

	rows, err := pool.Query(context.Background(), `SELECT `+db.VendorColumns+` FROM vendors WHERE status = 'ACTIVE'`)
	if err != nil {
		logger.LogError("Error fetching active vendors", err)
		return nil, err
	}
	defer rows.Close()

	var nearby []models.Vendor
	for rows.Next() {
		v, err := db.ScanVendor(rows)
		if err != nil {
			continue
		}
		if len(v.Location.Coordinates) < 2 {
			continue
		}
		vLng, vLat := v.Location.Coordinates[0], v.Location.Coordinates[1]
		distMeters := haversineMeters(lat, lng, vLat, vLng)
		if distMeters <= v.DeliveryRadius {
			nearby = append(nearby, v)
		}
	}
	return nearby, rows.Err()
}

func FetchVendorDashboard(c *fiber.Ctx) error {
	vendorID, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || vendorID == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	dashboard := models.VendorDashboard{
		LowStockProducts: []models.ProductStats{},
		InventoryLevels: &models.InventoryStats{
			LowStockProductsCount:   0,
			OutOfStockProductsCount: 0,
		},
		SalesByCategory:    []models.CategorySales{},
		TopSellingProducts: []models.ProductStats{},
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error fetching dashboard data", nil, fiber.StatusInternalServerError)
	}

	now := time.Now()
	startOfMonth := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, now.Location()).UnixMilli()

	var totalOrders, curMonthOrders, newOrders, inProcess, totalCustomers int64
	var totalSale, curMonthSale, newOrdersWorth, inProcessWorth float64

	err := pool.QueryRow(c.Context(), `
		SELECT
			COUNT(*),
			COALESCE(SUM(total_amount), 0),
			COUNT(*) FILTER (WHERE created_at >= $2),
			COALESCE(SUM(total_amount) FILTER (WHERE created_at >= $2), 0),
			COUNT(*) FILTER (WHERE order_status = 'AWAITING_CONFIRMATION'),
			COALESCE(SUM(total_amount) FILTER (WHERE order_status = 'AWAITING_CONFIRMATION'), 0),
			COUNT(*) FILTER (WHERE order_status IN ('IN_PROGRESS', 'OUT_FOR_DELIVERY')),
			COALESCE(SUM(total_amount) FILTER (WHERE order_status IN ('IN_PROGRESS', 'OUT_FOR_DELIVERY')), 0),
			COUNT(DISTINCT customer_id)
		FROM orders
		WHERE vendor_id = $1`,
		vendorID, startOfMonth,
	).Scan(
		&totalOrders, &totalSale,
		&curMonthOrders, &curMonthSale,
		&newOrders, &newOrdersWorth,
		&inProcess, &inProcessWorth,
		&totalCustomers,
	)
	if err != nil {
		logger.LogError("Error executing dashboard aggregation", err)
		return utils.SendResponse(c, false, "Error fetching dashboard data", nil, fiber.StatusInternalServerError)
	}

	dashboard.TotalOrders = int32(totalOrders)
	dashboard.TotalSale = totalSale
	dashboard.CurrentMonthOrders = int32(curMonthOrders)
	dashboard.CurrentMonthSale = curMonthSale
	dashboard.NewOrderCount = int32(newOrders)
	dashboard.NewOrdersWorth = newOrdersWorth
	dashboard.InProcessOrders = int32(inProcess)
	dashboard.InProcessOrdersWorth = inProcessWorth
	dashboard.TotalCustomers = int32(totalCustomers)
	if dashboard.TotalOrders > 0 {
		dashboard.AverageOrderValue = dashboard.TotalSale / float64(dashboard.TotalOrders)
	}

	return utils.SendResponse(c, true, "Dashboard data retrieved successfully", dashboard, fiber.StatusOK)
}

// GetVendorByID retrieves a vendor by ID
func GetVendorByID(c *fiber.Ctx) error {
	vendorID := c.Params("id")
	if vendorID == "" {
		return utils.SendResponse(c, false, "Vendor ID not found in context", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error fetching vendor", nil, fiber.StatusInternalServerError)
	}

	vendor, err := db.ScanVendor(pool.QueryRow(c.Context(), `SELECT `+db.VendorColumns+` FROM vendors WHERE id = $1`, vendorID))
	if errors.Is(err, pgx.ErrNoRows) {
		return utils.SendResponse(c, false, "Vendor not found", nil, fiber.StatusNotFound)
	}
	if err != nil {
		logger.LogError("Error fetching vendor", err)
		return utils.SendResponse(c, false, "Error fetching vendor", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Vendor found", vendor, fiber.StatusOK)
}

// UpdateStoreStatus handles opening/closing the vendor store
func UpdateStoreStatus(c *fiber.Ctx) error {
	vendorID, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || vendorID == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	var request struct {
		IsStoreOpen   bool   `json:"isStoreOpen"`
		ClosureReason string `json:"closureReason"`
	}
	if err := c.BodyParser(&request); err != nil {
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Failed to update store status", nil, fiber.StatusInternalServerError)
	}

	_, err := pool.Exec(c.Context(),
		`UPDATE vendors SET is_store_open = $1, reason_for_closure = $2, updated_at = $3 WHERE id = $4`,
		request.IsStoreOpen, request.ClosureReason, time.Now().UnixMilli(), vendorID,
	)
	if err != nil {
		logger.LogError("Failed to update store status", err)
		return utils.SendResponse(c, false, "Failed to update store status", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Store status updated successfully", nil, fiber.StatusOK)
}

// VendorLoginWithGoogle handles Google Sign-In authentication for vendors
func VendorLoginWithGoogle(c *fiber.Ctx) error {
	var requestBody struct {
		IDToken  string `json:"idToken" binding:"required"`
		FCMToken string `json:"fcmToken,omitempty"`
	}
	if err := c.BodyParser(&requestBody); err != nil {
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	ctx := context.Background()
	tokenInfo, err := utils.NewGoogleTokenVerifier().Verify(ctx, requestBody.IDToken)
	if err != nil {
		logger.LogError("Failed to verify Google token", err)
		return utils.SendResponse(c, false, "Failed to verify Google account", nil, fiber.StatusUnauthorized)
	}

	email := tokenInfo.Email
	googleID := tokenInfo.Sub
	if email == "" {
		return utils.SendResponse(c, false, "Email not found in Google account", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error checking vendor account", nil, fiber.StatusInternalServerError)
	}

	vendor, err := db.ScanVendor(pool.QueryRow(ctx, `SELECT `+db.VendorColumns+` FROM vendors WHERE email = $1 LIMIT 1`, email))
	if errors.Is(err, pgx.ErrNoRows) {
		return utils.SendResponse(c, false, "No vendor account found with this email. Please contact admin to create a vendor account.", nil, fiber.StatusNotFound)
	}
	if err != nil {
		logger.LogError("Database error while checking for existing vendor", err)
		return utils.SendResponse(c, false, "Error checking vendor account", nil, fiber.StatusInternalServerError)
	}

	if _, err := pool.Exec(ctx,
		`UPDATE vendors SET google_id = $1, auth_method = 'google', fcm_token = $2, updated_at = $3 WHERE id = $4`,
		googleID, requestBody.FCMToken, time.Now().UnixMilli(), vendor.ID,
	); err != nil {
		logger.LogError("Failed to update Google ID for existing vendor", err)
	}

	token, err := generate.TokenGeneratorfunc(vendor.ID)
	if err != nil {
		return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
	}

	res, _ := service.FilterNonEmptyFields(vendor)
	return utils.SendResponse(c, true, "Login successful", fiber.Map{"vendor": res, "token": token}, fiber.StatusOK)
}

func GetCustomersByVendor(c *fiber.Ctx) error {
	vendorId, _ := utils.GetUserIdFromToken(c)
	if vendorId == "" {
		return utils.SendResponse(c, false, "Unauthorized", nil, fiber.StatusUnauthorized)
	}

	vendor, err := utils.GetVendorByID(vendorId)
	if err != nil {
		return utils.SendResponse(c, false, "Vendor not found", nil, fiber.StatusNotFound)
	}

	customers, err := service.GetCustomersByPostalCode(c.Context(), strconv.Itoa(vendor.BusinessPinCode))
	if err != nil {
		if strings.Contains(err.Error(), "not initialized") {
			return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
		}
		return utils.SendResponse(c, false, "Failed to fetch customers", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Customers fetched successfully", customers, fiber.StatusOK)
}
