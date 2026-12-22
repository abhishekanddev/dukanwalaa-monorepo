package controller

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"os"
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

// SendOtpDeffered handles sending OTP requests
func SendOtpDeffered(c *fiber.Ctx) error {
	mobile := c.Params("mobile")
	if len(mobile) != 10 {
		return utils.SendResponse(c, false, "Invalid mobile number", nil, fiber.StatusBadRequest)
	}

	sendRequest := otpless.SendOTPRequest{PhoneNumber: "+91" + mobile}
	result, err := otpless.SendOTP(sendRequest, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		logger.LogError("Failed to send OTP", err)
		return utils.SendResponse(c, false, "Failed to send OTP. Please try again later.", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "OTP sent successfully.", fiber.Map{"order_id": result.OrderID}, fiber.StatusOK)
}

func SendOtp(c *fiber.Ctx) error {
	var requestBody struct {
		Mobile string `json:"mobile" binding:"required"`
	}
	if err := c.BodyParser(&requestBody); err != nil {
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	mobile := requestBody.Mobile
	if len(mobile) != 10 {
		return utils.SendResponse(c, false, "Invalid mobile number", nil, fiber.StatusBadRequest)
	}

	sendRequest := otpless.SendOTPRequest{PhoneNumber: "+91" + mobile}
	result, err := otpless.SendOTP(sendRequest, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		logger.LogError("Failed to send OTP", err)
		return utils.SendResponse(c, false, "Failed to send OTP. Please try again later.", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "OTP sent successfully.", fiber.Map{"order_id": result.OrderID}, fiber.StatusOK)
}

func ResendOtp(c *fiber.Ctx) error {
	orderId := c.Params("orderId")
	if orderId == "" {
		return utils.SendResponse(c, false, "Please provide orderId", nil, fiber.StatusBadRequest)
	}

	result, err := otpless.ResendOTP(orderId, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		logger.LogError("Failed to send OTP", err)
		return utils.SendResponse(c, false, utils.ExtractForOTPLessError(err.Error()), nil, fiber.StatusBadRequest)
	}

	return utils.SendResponse(c, true, "OTP resent successfully.", fiber.Map{"order_id": result.OrderID}, fiber.StatusOK)
}

// VerifyOtp handles OTP verification and customer login
func VerifyOtp(c *fiber.Ctx) error {
	var loginRequest struct {
		OrderID   string `json:"orderId"`
		OTP       string `json:"otp"`
		Mobile    string `json:"mobile" binding:"required"`
		Reference string `json:"reference,omitempty"`
		FcmToken  string `json:"fcmToken,omitempty"`
	}

	if err := c.BodyParser(&loginRequest); err != nil {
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
		return utils.SendResponse(c, false, "Failed to create or update customer", nil, fiber.StatusInternalServerError)
	}

	now := time.Now().UnixMilli()
	customer, err := db.ScanCustomer(pool.QueryRow(c.Context(), `SELECT `+db.CustomerColumns+` FROM customers WHERE mobile = $1 LIMIT 1`, loginRequest.Mobile))
	if errors.Is(err, pgx.ErrNoRows) {
		customer = models.Customer{
			ID:        initializers.NewID(),
			Mobile:    loginRequest.Mobile,
			Reference: loginRequest.Reference,
			Status:    "ACTIVE",
			FcmToken:  loginRequest.FcmToken,
			CreatedAt: now,
			UpdatedAt: now,
		}
		_, err = pool.Exec(c.Context(),
			`INSERT INTO customers (id, mobile, reference, status, fcm_token, created_at, updated_at)
			 VALUES ($1, $2, $3, $4, $5, $6, $7)`,
			customer.ID, customer.Mobile, customer.Reference, customer.Status, customer.FcmToken, customer.CreatedAt, customer.UpdatedAt,
		)
	} else if err == nil {
		customer.FcmToken = loginRequest.FcmToken
		customer.UpdatedAt = now
		_, err = pool.Exec(c.Context(), `UPDATE customers SET fcm_token = $1, updated_at = $2 WHERE id = $3`, customer.FcmToken, now, customer.ID)
	}
	if err != nil {
		logger.LogError("Failed to upsert customer", err)
		return utils.SendResponse(c, false, "Failed to create or update customer", nil, fiber.StatusInternalServerError)
	}

	token, err := generate.TokenGeneratorfunc(customer.ID)
	if err != nil {
		return utils.SendResponse(c, false, "Failed to generate token", nil, fiber.StatusInternalServerError)
	}

	res, _ := service.FilterNonEmptyFields(customer)
	return utils.SendResponse(c, true, "Login successful", fiber.Map{"customer": res, "token": token}, fiber.StatusOK)
}

func UpdateCustomer(c *fiber.Ctx) error {
	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	var customer models.Customer
	customer.ID = id
	if err := c.BodyParser(&customer); err != nil {
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}
	customer.ID = id
	if customer.FirstName == "" || customer.LastName == "" {
		return utils.SendResponse(c, false, "First Name and Last Name are required", nil, fiber.StatusBadRequest)
	}

	currentTime := time.Now().UnixMilli()
	if customer.CreatedAt == 0 {
		customer.CreatedAt = currentTime
	}
	customer.UpdatedAt = currentTime

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error upserting customer", nil, fiber.StatusInternalServerError)
	}

	_, err := pool.Exec(c.Context(),
		`INSERT INTO customers (id, first_name, last_name, display_name, email, address_list, status, created_at, updated_at)
		 VALUES ($1, $2, $3, $4, $5, $6, 'ACTIVE', $7, $8)
		 ON CONFLICT (id) DO UPDATE SET
			first_name = EXCLUDED.first_name,
			last_name = EXCLUDED.last_name,
			display_name = EXCLUDED.display_name,
			email = EXCLUDED.email,
			address_list = EXCLUDED.address_list,
			updated_at = EXCLUDED.updated_at`,
		customer.ID, customer.FirstName, customer.LastName, customer.DisplayName,
		customer.Email, db.MarshalJSON(customer.AddressList, "[]"), customer.CreatedAt, customer.UpdatedAt,
	)
	if err != nil {
		logger.LogError("Error upserting customer", err)
		return utils.SendResponse(c, false, "Error upserting customer", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Customer updated successfully", customer, fiber.StatusOK)
}

func FetchAccount(c *fiber.Ctx) error {
	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Failed to fetch account", nil, http.StatusInternalServerError)
	}

	foundUser, err := db.ScanCustomer(pool.QueryRow(c.Context(), `SELECT `+db.CustomerColumns+` FROM customers WHERE id = $1`, id))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return utils.SendResponse(c, false, "No Account found", nil, http.StatusNotFound)
		}
		logger.LogError("Error fetching account", err)
		return utils.SendResponse(c, false, "Failed to fetch account", nil, http.StatusInternalServerError)
	}

	res, err := service.FilterNonEmptyFields(foundUser)
	if err != nil {
		return utils.SendResponse(c, false, "Error processing account data", nil, http.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Account fetched successfully", res, http.StatusOK)
}

// FetchAddress retrieves the default address for the authenticated user
func FetchAddress(c *fiber.Ctx) error {
	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, http.StatusUnauthorized)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Failed to fetch address", nil, http.StatusInternalServerError)
	}

	address, err := db.ScanAddress(pool.QueryRow(c.Context(),
		`SELECT `+db.AddressColumns+` FROM addresses WHERE customer_id = $1 AND is_default = TRUE LIMIT 1`,
		id,
	))
	if errors.Is(err, pgx.ErrNoRows) {
		// Fallback to address_list stored on customer record
		cust, cerr := db.ScanCustomer(pool.QueryRow(c.Context(), `SELECT `+db.CustomerColumns+` FROM customers WHERE id = $1`, id))
		if cerr == nil && len(cust.AddressList) > 0 {
			for _, a := range cust.AddressList {
				if a.IsDefault {
					return utils.SendResponse(c, true, "Default address fetched successfully", a, http.StatusOK)
				}
			}
			return utils.SendResponse(c, true, "Default address fetched successfully", cust.AddressList[0], http.StatusOK)
		}
		return utils.SendResponse(c, false, "No address found", nil, http.StatusNoContent)
	}
	if err != nil {
		logger.LogError("Failed to fetch address", err)
		return utils.SendResponse(c, false, "Failed to fetch address", nil, http.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Default address fetched successfully", address, http.StatusOK)
}

// DeleteAccount handles the deletion of a customer account
func DeleteAccount(c *fiber.Ctx) error {
	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, http.StatusUnauthorized)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Failed to delete account", nil, http.StatusInternalServerError)
	}

	tag, err := pool.Exec(c.Context(), `UPDATE customers SET deleted_at = $1 WHERE id = $2`, time.Now().UnixMilli(), id)
	if err != nil {
		logger.LogError("Failed to delete account: ", err)
		return utils.SendResponse(c, false, "Failed to delete account", nil, http.StatusInternalServerError)
	}
	if tag.RowsAffected() == 0 {
		return utils.SendResponse(c, false, "Customer not found", nil, http.StatusNotFound)
	}

	return utils.SendResponse(c, true, "Account deleted successfully", nil, http.StatusOK)
}

// UpsertAddress upserts the address for the authenticated user
func UpsertAddress(c *fiber.Ctx) error {
	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	var address models.Address
	if err := c.BodyParser(&address); err != nil {
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	currentTime := time.Now().UnixMilli()
	if address.CreatedAt == 0 {
		address.CreatedAt = currentTime
	}
	address.UpdatedAt = currentTime

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error upserting customer", nil, fiber.StatusInternalServerError)
	}

	addressList := []models.Address{address}
	_, err := pool.Exec(c.Context(),
		`INSERT INTO customers (id, address_list, status, created_at, updated_at)
		 VALUES ($1, $2, 'ACTIVE', $3, $4)
		 ON CONFLICT (id) DO UPDATE SET
			address_list = EXCLUDED.address_list,
			updated_at = EXCLUDED.updated_at`,
		id, db.MarshalJSON(addressList, "[]"), currentTime, address.UpdatedAt,
	)
	if err != nil {
		logger.LogError("Error upserting customer", err)
		return utils.SendResponse(c, false, "Error upserting customer", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Address updated successfully", address, fiber.StatusOK)
}

// InsertAddress inserts a new address for a customer
func InsertAddress(c *fiber.Ctx) error {
	customerID, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || customerID == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, http.StatusUnauthorized)
	}

	var newAddress models.Address
	if err := c.BodyParser(&newAddress); err != nil {
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	if newAddress.Line1 == "" || newAddress.City == "" || newAddress.State == "" || newAddress.Country == "" || newAddress.PostalCode == "" {
		return utils.SendResponse(c, false, "Missing required address fields", nil, http.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Failed to insert address", nil, http.StatusInternalServerError)
	}

	newAddress.ID = initializers.NewID()
	newAddress.CustomerID = customerID
	newAddress.CreatedAt = time.Now().UnixMilli()
	newAddress.UpdatedAt = newAddress.CreatedAt

	if newAddress.IsDefault {
		if _, err := pool.Exec(context.Background(), `UPDATE addresses SET is_default = FALSE WHERE customer_id = $1 AND is_default = TRUE`, customerID); err != nil {
			logger.LogError("Failed to unset other default addresses", err)
			return utils.SendResponse(c, false, "Failed to unset other default addresses", nil, http.StatusInternalServerError)
		}
	}

	_, err := pool.Exec(context.Background(),
		`INSERT INTO addresses (id, customer_id, line1, line2, city, state, country, postal_code, latitude, longitude, is_default, created_at, updated_at)
		 VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)`,
		newAddress.ID, newAddress.CustomerID, newAddress.Line1, newAddress.Line2, newAddress.City,
		newAddress.State, newAddress.Country, newAddress.PostalCode, newAddress.Latitude, newAddress.Longitude,
		newAddress.IsDefault, newAddress.CreatedAt, newAddress.UpdatedAt,
	)
	if err != nil {
		logger.LogError("Failed to insert address", err)
		return utils.SendResponse(c, false, "Failed to insert address", nil, http.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Address inserted successfully", newAddress, http.StatusCreated)
}

// UpdateAddress updates an existing address for a customer
func UpdateAddress(c *fiber.Ctx) error {
	customerID, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || customerID == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, http.StatusUnauthorized)
	}

	var updatedAddress models.Address
	if err := c.BodyParser(&updatedAddress); err != nil {
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}
	if updatedAddress.ID == "" {
		return utils.SendResponse(c, false, "Address ID is required", nil, http.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error updating address", nil, http.StatusInternalServerError)
	}

	updatedAddress.UpdatedAt = time.Now().UnixMilli()
	tag, err := pool.Exec(context.Background(),
		`UPDATE addresses SET
			line1 = $1, line2 = $2, city = $3, state = $4, country = $5,
			postal_code = $6, latitude = $7, longitude = $8, is_default = $9, updated_at = $10
		 WHERE id = $11 AND customer_id = $12`,
		updatedAddress.Line1, updatedAddress.Line2, updatedAddress.City, updatedAddress.State, updatedAddress.Country,
		updatedAddress.PostalCode, updatedAddress.Latitude, updatedAddress.Longitude, updatedAddress.IsDefault,
		updatedAddress.UpdatedAt, updatedAddress.ID, customerID,
	)
	if err != nil {
		logger.LogError("Error updating address", err)
		return utils.SendResponse(c, false, "Error updating address", nil, http.StatusInternalServerError)
	}
	if tag.RowsAffected() == 0 {
		return utils.SendResponse(c, false, "Address not found or does not belong to the customer", nil, http.StatusNotFound)
	}

	return utils.SendResponse(c, true, "Address updated successfully", nil, http.StatusOK)
}

// Logout handles user logout
func Logout(c *fiber.Ctx) error {
	userID, err := utils.GetUserIdFromToken(c)
	if err != nil || userID == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, http.StatusUnauthorized)
	}

	var requestBody struct {
		FCMToken string `json:"fcmToken" binding:"required"`
	}
	if err := c.BodyParser(&requestBody); err != nil {
		return utils.SendResponse(c, false, "Invalid request body", nil, http.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Failed to remove FCM token", nil, http.StatusInternalServerError)
	}

	var fcmTokensRaw []byte
	var fcmToken string
	err = pool.QueryRow(c.Context(), `SELECT fcm_token, fcm_tokens FROM customers WHERE id = $1`, userID).Scan(&fcmToken, &fcmTokensRaw)
	if errors.Is(err, pgx.ErrNoRows) {
		return utils.SendResponse(c, false, "User  not found", nil, http.StatusNotFound)
	}
	if err != nil {
		return utils.SendResponse(c, false, "Failed to remove FCM token", nil, http.StatusInternalServerError)
	}

	var tokens []string
	_ = json.Unmarshal(fcmTokensRaw, &tokens)
	filtered := make([]string, 0, len(tokens))
	for _, t := range tokens {
		if t != requestBody.FCMToken {
			filtered = append(filtered, t)
		}
	}
	if fcmToken == requestBody.FCMToken {
		fcmToken = ""
	}

	if _, err := pool.Exec(c.Context(),
		`UPDATE customers SET fcm_token = $1, fcm_tokens = $2, updated_at = $3 WHERE id = $4`,
		fcmToken, db.MarshalJSON(filtered, "[]"), time.Now().UnixMilli(), userID,
	); err != nil {
		return utils.SendResponse(c, false, "Failed to remove FCM token", nil, http.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "User  logged out successfully", nil, http.StatusOK)
}

// LoginWithGoogle handles Google Sign-In authentication
func LoginWithGoogle(c *fiber.Ctx) error {
	var requestBody struct {
		IDToken  string `json:"idToken" binding:"required"`
		Mobile   string `json:"mobile,omitempty"`
		FCMToken string `json:"fcmToken,omitempty"`
	}
	if err := c.BodyParser(&requestBody); err != nil {
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	ctx := context.Background()
	tokenInfo, err := utils.NewGoogleTokenVerifier().Verify(ctx, requestBody.IDToken)
	if err != nil {
		logger.LogError("Invalid Google ID token", err)
		errorMessage := "Invalid Google authentication token"
		if err.Error() == "email is not verified" {
			errorMessage = "Your Google email is not verified. Please verify your email and try again."
		} else if err.Error() == "token is expired" {
			errorMessage = "Your authentication token has expired. Please sign in again."
		}
		return utils.SendResponse(c, false, errorMessage, nil, fiber.StatusUnauthorized)
	}

	email := tokenInfo.Email
	googleID := tokenInfo.Sub
	name := tokenInfo.Name
	if name == "" {
		if atIndex := strings.Index(email, "@"); atIndex > 0 {
			name = email[:atIndex]
		} else {
			name = "Google User"
		}
	}
	if email == "" {
		return utils.SendResponse(c, false, "Email not found in Google account", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error checking user account", nil, fiber.StatusInternalServerError)
	}

	mobile := requestBody.Mobile
	if mobile != "" {
		existingWithMobile, mobileErr := db.ScanCustomer(pool.QueryRow(ctx, `SELECT `+db.CustomerColumns+` FROM customers WHERE mobile = $1 LIMIT 1`, mobile))
		if mobileErr == nil && existingWithMobile.Email != email {
			return utils.SendResponse(c, false,
				"This mobile number is already linked to another account. Please use a different mobile number.",
				nil, fiber.StatusConflict)
		}
	}

	customer, err := db.ScanCustomer(pool.QueryRow(ctx, `SELECT `+db.CustomerColumns+` FROM customers WHERE email = $1 LIMIT 1`, email))
	if errors.Is(err, pgx.ErrNoRows) {
		currentTime := time.Now().UnixMilli()
		nameParts := utils.SplitName(name)
		firstName := nameParts[0]
		lastName := ""
		if len(nameParts) > 1 {
			lastName = nameParts[1]
		}

		newCustomer := models.Customer{
			ID:          initializers.NewID(),
			Email:       email,
			GoogleID:    googleID,
			FirstName:   firstName,
			LastName:    lastName,
			DisplayName: name,
			Mobile:      mobile,
			Status:      "ACTIVE",
			AuthMethod:  "google",
			FcmToken:    requestBody.FCMToken,
			CreatedAt:   currentTime,
			UpdatedAt:   currentTime,
		}

		_, err = pool.Exec(ctx,
			`INSERT INTO customers (id, email, google_id, first_name, last_name, display_name, mobile, status, auth_method, fcm_token, created_at, updated_at)
			 VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)`,
			newCustomer.ID, newCustomer.Email, newCustomer.GoogleID, newCustomer.FirstName, newCustomer.LastName,
			newCustomer.DisplayName, newCustomer.Mobile, newCustomer.Status, newCustomer.AuthMethod, newCustomer.FcmToken,
			newCustomer.CreatedAt, newCustomer.UpdatedAt,
		)
		if err != nil {
			logger.LogError("Failed to create customer with Google account", err)
			return utils.SendResponse(c, false, "Failed to create account", nil, fiber.StatusInternalServerError)
		}

		if mobile == "" {
			return utils.SendResponse(c, true, "MOBILE_NOT_FOUND", fiber.Map{"email": email, "name": name}, fiber.StatusOK)
		}

		token, err := generate.TokenGeneratorfunc(newCustomer.ID)
		if err != nil {
			return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
		}
		return utils.SendResponse(c, true, "Login successful", fiber.Map{"customer": newCustomer, "token": token}, fiber.StatusOK)
	} else if err != nil {
		return utils.SendResponse(c, false, "Error checking user account", nil, fiber.StatusInternalServerError)
	}

	_, _ = pool.Exec(ctx,
		`UPDATE customers SET google_id = $1, auth_method = 'google', fcm_token = $2, updated_at = $3 WHERE id = $4`,
		googleID, requestBody.FCMToken, time.Now().UnixMilli(), customer.ID,
	)

	if customer.Mobile == "" && mobile == "" {
		return utils.SendResponse(c, true, "MOBILE_NOT_FOUND", fiber.Map{"email": email, "name": customer.DisplayName}, fiber.StatusOK)
	} else if customer.Mobile == "" && mobile != "" {
		if _, err := pool.Exec(ctx, `UPDATE customers SET mobile = $1, updated_at = $2 WHERE id = $3`, mobile, time.Now().UnixMilli(), customer.ID); err != nil {
			return utils.SendResponse(c, false, "Failed to update mobile number", nil, fiber.StatusInternalServerError)
		}
		customer.Mobile = mobile
	}

	jwtToken, err := generate.TokenGeneratorfunc(customer.ID)
	if err != nil {
		return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
	}

	res, _ := service.FilterNonEmptyFields(customer)
	return utils.SendResponse(c, true, "Login successful", fiber.Map{"customer": res, "token": jwtToken}, fiber.StatusOK)
}

// UpdateMobileForGoogle updates the mobile number for a Google-authenticated user
func UpdateMobileForGoogle(c *fiber.Ctx) error {
	var requestBody struct {
		Email  string `json:"email" binding:"required"`
		Mobile string `json:"mobile" binding:"required"`
	}
	if err := c.BodyParser(&requestBody); err != nil {
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}
	if len(requestBody.Mobile) != 10 {
		return utils.SendResponse(c, false, "Invalid mobile number", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error finding user account", nil, fiber.StatusInternalServerError)
	}

	existingWithMobile, mobileErr := db.ScanCustomer(pool.QueryRow(c.Context(), `SELECT `+db.CustomerColumns+` FROM customers WHERE mobile = $1 LIMIT 1`, requestBody.Mobile))
	if mobileErr == nil {
		if existingWithMobile.Email != "" && existingWithMobile.Email != requestBody.Email {
			return utils.SendResponse(c, false,
				fmt.Sprintf("This mobile number is already linked with %s. Please use a different mobile number.", existingWithMobile.Email),
				nil, fiber.StatusConflict)
		} else if existingWithMobile.Email == "" {
			gmailCustomer, gmailErr := db.ScanCustomer(pool.QueryRow(c.Context(), `SELECT `+db.CustomerColumns+` FROM customers WHERE email = $1 LIMIT 1`, requestBody.Email))
			now := time.Now().UnixMilli()
			if gmailErr == nil {
				_, err := pool.Exec(c.Context(),
					`UPDATE customers SET email = $1, google_id = $2, first_name = $3, last_name = $4, display_name = $5,
					 auth_method = $6, fcm_token = $7, updated_at = $8 WHERE id = $9`,
					requestBody.Email, gmailCustomer.GoogleID, gmailCustomer.FirstName, gmailCustomer.LastName,
					gmailCustomer.DisplayName, gmailCustomer.AuthMethod, gmailCustomer.FcmToken, now, existingWithMobile.ID,
				)
				if err != nil {
					return utils.SendResponse(c, false, "Failed to update account", nil, fiber.StatusInternalServerError)
				}
				_, _ = pool.Exec(c.Context(), `DELETE FROM customers WHERE id = $1`, gmailCustomer.ID)

				existingWithMobile.Email = requestBody.Email
				existingWithMobile.GoogleID = gmailCustomer.GoogleID
				existingWithMobile.FirstName = gmailCustomer.FirstName
				existingWithMobile.LastName = gmailCustomer.LastName
				existingWithMobile.DisplayName = gmailCustomer.DisplayName
				existingWithMobile.AuthMethod = gmailCustomer.AuthMethod
				existingWithMobile.FcmToken = gmailCustomer.FcmToken
				existingWithMobile.UpdatedAt = now
			} else {
				_, err := pool.Exec(c.Context(),
					`UPDATE customers SET email = $1, updated_at = $2 WHERE id = $3`,
					requestBody.Email, now, existingWithMobile.ID,
				)
				if err != nil {
					return utils.SendResponse(c, false, "Failed to update account", nil, fiber.StatusInternalServerError)
				}
				existingWithMobile.Email = requestBody.Email
				existingWithMobile.UpdatedAt = now
			}

			token, err := generate.TokenGeneratorfunc(existingWithMobile.ID)
			if err != nil {
				return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
			}
			res, _ := service.FilterNonEmptyFields(existingWithMobile)
			return utils.SendResponse(c, true, "Account updated successfully", fiber.Map{"customer": res, "token": token}, fiber.StatusOK)
		} else if existingWithMobile.Email == requestBody.Email {
			token, err := generate.TokenGeneratorfunc(existingWithMobile.ID)
			if err != nil {
				return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
			}
			res, _ := service.FilterNonEmptyFields(existingWithMobile)
			return utils.SendResponse(c, true, "Login successful", fiber.Map{"customer": res, "token": token}, fiber.StatusOK)
		}
	}

	customer, err := db.ScanCustomer(pool.QueryRow(c.Context(), `SELECT `+db.CustomerColumns+` FROM customers WHERE email = $1 LIMIT 1`, requestBody.Email))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return utils.SendResponse(c, false, "User not found", nil, fiber.StatusNotFound)
		}
		return utils.SendResponse(c, false, "Error finding user account", nil, fiber.StatusInternalServerError)
	}

	if _, err := pool.Exec(c.Context(), `UPDATE customers SET mobile = $1, updated_at = $2 WHERE id = $3`, requestBody.Mobile, time.Now().UnixMilli(), customer.ID); err != nil {
		return utils.SendResponse(c, false, "Failed to update mobile number", nil, fiber.StatusInternalServerError)
	}

	token, err := generate.TokenGeneratorfunc(customer.ID)
	if err != nil {
		return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
	}
	customer.Mobile = requestBody.Mobile
	res, _ := service.FilterNonEmptyFields(customer)
	return utils.SendResponse(c, true, "Mobile number updated successfully", fiber.Map{"customer": res, "token": token}, fiber.StatusOK)
}

func SendAdminOtp(c *fiber.Ctx) error {
	var requestBody struct {
		Mobile string `json:"mobile" binding:"required"`
	}
	if err := c.BodyParser(&requestBody); err != nil {
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}
	mobile := requestBody.Mobile
	if len(mobile) != 10 {
		return utils.SendResponse(c, false, "Invalid mobile number", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	_, errFind := db.ScanVendor(pool.QueryRow(c.Context(), `SELECT `+db.VendorColumns+` FROM vendors WHERE mobile = $1 AND role = 'admin' LIMIT 1`, mobile))
	if errors.Is(errFind, pgx.ErrNoRows) {
		return utils.SendResponse(c, false, "You are not a admin", nil, fiber.StatusNoContent)
	}

	sendRequest := otpless.SendOTPRequest{PhoneNumber: "+91" + mobile}
	result, err := otpless.SendOTP(sendRequest, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		return utils.SendResponse(c, false, "Failed to send OTP. Please try again later.", nil, fiber.StatusBadRequest)
	}

	return utils.SendResponse(c, true, "OTP sent successfully.", fiber.Map{"order_id": result.OrderID}, fiber.StatusOK)
}

func VerifyAdminOtp(c *fiber.Ctx) error {
	var loginRequest struct {
		OrderID   string `json:"orderId"`
		OTP       string `json:"otp"`
		Mobile    string `json:"mobile" binding:"required"`
		Reference string `json:"reference,omitempty"`
		FcmToken  string `json:"fcmToken,omitempty"`
	}
	if err := c.BodyParser(&loginRequest); err != nil {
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
	vendor, err := db.ScanVendor(pool.QueryRow(c.Context(), `SELECT `+db.VendorColumns+` FROM vendors WHERE mobile = $1 AND role = 'admin' LIMIT 1`, loginRequest.Mobile))
	if errors.Is(err, pgx.ErrNoRows) {
		vendor = models.Vendor{
			ID:        initializers.NewID(),
			Mobile:    loginRequest.Mobile,
			Reference: loginRequest.Reference,
			Status:    "ACTIVE",
			Role:      "admin",
			FcmToken:  loginRequest.FcmToken,
			CreatedAt: now,
			UpdatedAt: now,
		}
		_, err = pool.Exec(c.Context(),
			`INSERT INTO vendors (id, mobile, reference, status, role, fcm_token, created_at, updated_at)
			 VALUES ($1,$2,$3,$4,$5,$6,$7,$8)`,
			vendor.ID, vendor.Mobile, vendor.Reference, vendor.Status, vendor.Role, vendor.FcmToken, vendor.CreatedAt, vendor.UpdatedAt,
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
		return utils.SendResponse(c, false, "Failed to create or update vendor", nil, fiber.StatusInternalServerError)
	}

	token, err := generate.TokenGeneratorfunc(vendor.ID)
	if err != nil {
		return utils.SendResponse(c, false, "Failed to generate token", nil, fiber.StatusInternalServerError)
	}

	res, _ := service.FilterNonEmptyFields(vendor)
	return utils.SendResponse(c, true, "Login successful", fiber.Map{"vendor": res, "token": token}, fiber.StatusOK)
}
