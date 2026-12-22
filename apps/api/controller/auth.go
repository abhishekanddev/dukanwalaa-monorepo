package controller

import (
	"context"
	"fmt"
	"net/http"
	"os"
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

// SendOtp handles sending OTP requests
func SendOtpDeffered(c *fiber.Ctx) error {
	mobile := c.Params("mobile")

	// Validate mobile number
	if len(mobile) != 10 {
		logger.LogError("Invalid mobile number provided", nil)
		return utils.SendResponse(c, false, "Invalid mobile number", nil, fiber.StatusBadRequest)
	}

	sendRequest := otpless.SendOTPRequest{
		PhoneNumber: "+91" + mobile,
	}

	result, err := otpless.SendOTP(sendRequest, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		logger.LogError("Failed to send OTP", err)
		return utils.SendResponse(c, false, "Failed to send OTP. Please try again later.", nil, fiber.StatusInternalServerError)
	}

	logger.LogInfo("OTP sent successfully", map[string]interface{}{"result": result})
	return utils.SendResponse(c, true, "OTP sent successfully.", fiber.Map{
		"order_id": result.OrderID,
	}, fiber.StatusOK)
}

func SendOtp(c *fiber.Ctx) error {
	var requestBody struct {
		Mobile string `json:"mobile" binding:"required"`
	}
	if err := c.BodyParser(&requestBody); err != nil {
		logger.LogError("Error parsing request body", err)
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	mobile := requestBody.Mobile

	// Validate mobile number
	if len(mobile) != 10 {
		logger.LogError("Invalid mobile number provided", nil)
		return utils.SendResponse(c, false, "Invalid mobile number", nil, fiber.StatusBadRequest)
	}

	sendRequest := otpless.SendOTPRequest{
		PhoneNumber: "+91" + mobile,
	}

	result, err := otpless.SendOTP(sendRequest, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		logger.LogError("Failed to send OTP", err)
		return utils.SendResponse(c, false, "Failed to send OTP. Please try again later.", nil, fiber.StatusInternalServerError)
	}

	logger.LogInfo("OTP sent successfully", map[string]interface{}{"result": result})
	return utils.SendResponse(c, true, "OTP sent successfully.", fiber.Map{
		"order_id": result.OrderID,
	}, fiber.StatusOK)
}

func ResendOtp(c *fiber.Ctx) error {
	orderId := c.Params("orderId")

	// Validate order id
	if orderId == "" {
		logger.LogError("Invalid order id", nil)
		return utils.SendResponse(c, false, "Please provide orderId", nil, fiber.StatusBadRequest)
	}

	result, err := otpless.ResendOTP(orderId, os.Getenv("OTPLESS_ID"), os.Getenv("OTLESS_SEC"))
	if err != nil {
		logger.LogError("Failed to send OTP", err)
		return utils.SendResponse(c, false, utils.ExtractForOTPLessError(err.Error()), nil, fiber.StatusBadRequest)
	}

	logger.LogInfo("OTP resent successfully", map[string]interface{}{"result": result})
	return utils.SendResponse(c, true, "OTP resent successfully.", fiber.Map{
		"order_id": result.OrderID,
	}, fiber.StatusOK)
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

	var customer models.Customer
	filter := bson.M{"mobile": loginRequest.Mobile}
	update := bson.M{
		"$set": bson.M{
			"fcmToken":  loginRequest.FcmToken,
			"updatedAt": time.Now().UnixMilli(),
		},
		"$setOnInsert": bson.M{
			"reference": loginRequest.Reference,
			"status":    "ACTIVE",
			"createdAt": time.Now().UnixMilli(),
		},
	}

	// Use findOneAndUpdate with upsert option
	opts := options.FindOneAndUpdate().SetUpsert(true).SetReturnDocument(options.After)
	err = initializers.CustomerData().FindOneAndUpdate(c.Context(), filter, update, opts).Decode(&customer)
	if err != nil {
		logger.LogError("Failed to upsert customer", err)
		return utils.SendResponse(c, false, "Failed to create or update customer", nil, fiber.StatusInternalServerError)
	}
	token, err := generate.TokenGeneratorfunc(customer.ID)
	if err != nil {
		logger.LogError("Failed to generate token", err)
		return utils.SendResponse(c, false, "Failed to generate token", nil, fiber.StatusInternalServerError)
	}

	type ResponseData struct {
		Customer interface{} `json:"customer"`
		Token    string      `json:"token"`
	}

	res, _ := service.FilterNonEmptyFields(customer)
	responseData := ResponseData{Customer: res, Token: token}

	logger.LogInfo("User logged in", map[string]interface{}{"Name": customer.DisplayName, "ID": customer.ID})

	return utils.SendResponse(c, true, "Login successful", responseData, fiber.StatusOK)
}

func UpdateCustomer(c *fiber.Ctx) error {

	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	var customer models.Customer
	customer.ID = id

	// Parse the request body into the customer struct
	if err := c.BodyParser(&customer); err != nil {
		logger.LogError("Error parsing request body", err)
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	// Validate required fields
	if customer.FirstName == "" || customer.LastName == "" {
		return utils.SendResponse(c, false, "First Name and Last Name are required", nil, fiber.StatusBadRequest)
	}

	// Set current timestamps for creation and update
	currentTime := time.Now().UnixMilli()
	if customer.CreatedAt == 0 {
		customer.CreatedAt = currentTime
	}
	customer.UpdatedAt = currentTime

	// Check if customer exists and perform an upsert
	objectId, err := primitive.ObjectIDFromHex(customer.ID)
	if err != nil {
		logger.LogError("Invalid Customer ID", err)
		return utils.SendResponse(c, false, "Invalid Customer ID", nil, fiber.StatusBadRequest)
	}

	// Upsert operation: update if exists, create if not
	filter := bson.M{"_id": objectId}
	update := bson.M{
		"$set": bson.M{
			"first_name":   customer.FirstName,
			"last_name":    customer.LastName,
			"display_name": customer.DisplayName,
			"email":        customer.Email,
			"address_list": customer.AddressList,
			"updated_at":   customer.UpdatedAt,
		},
	}

	// Execute upsert
	_, err = initializers.CustomerData().UpdateOne(c.Context(), filter, update, options.Update().SetUpsert(true))
	if err != nil {
		logger.LogError("Error upserting customer", err)
		return utils.SendResponse(c, false, "Error upserting customer", nil, fiber.StatusInternalServerError)
	}

	// Send success response
	return utils.SendResponse(c, true, "Customer updated successfully", customer, fiber.StatusOK)
}

func FetchAccount(c *fiber.Ctx) error {
	var foundUser models.Customer

	// Get user ID from the token
	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)

	}

	// Convert the user ID to MongoDB ObjectID
	objID, err := primitive.ObjectIDFromHex(id)
	if err != nil {
		return utils.SendResponse(c, false, "Invalid user ID format", nil, http.StatusBadRequest)
	}

	// Attempt to find the user in the database
	err = initializers.CustomerData().FindOne(c.Context(), bson.M{"_id": objID}).Decode(&foundUser)
	if err != nil {
		if err == mongo.ErrNoDocuments {
			logger.LogInfo("No Account found", map[string]interface{}{
				"userID": id,
			})
			return utils.SendResponse(c, false, "No Account found", nil, http.StatusNotFound)
		}
		logger.LogError("Error fetching account", err)
		return utils.SendResponse(c, false, "Failed to fetch account", nil, http.StatusInternalServerError)
	}

	// Clean up the user struct by removing empty string fields
	res, err := service.FilterNonEmptyFields(foundUser)
	if err != nil {
		logger.LogError("Error filtering user fields", err)
		return utils.SendResponse(c, false, "Error processing account data", nil, http.StatusInternalServerError)
	}

	// Send success response with user data
	logger.LogInfo("Account fetched successfully", map[string]interface{}{
		"userID": id,
	})

	return utils.SendResponse(c, true, "Account fetched successfully", res, http.StatusOK)
}

// FetchAddress retrieves the default address for the authenticated user
func FetchAddress(c *fiber.Ctx) error {
	// Extract User ID from the token
	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, http.StatusUnauthorized)
	}

	// Filter to find the address by customer ID and IsDefault = true
	filter := bson.M{"customerId": id, "isDefault": true} // Add condition for IsDefault

	var address models.Address
	err := initializers.CustomerData().FindOne(c.Context(), filter).Decode(&address)
	if err != nil {
		if err == mongo.ErrNoDocuments {
			logger.LogInfo("Address not found", map[string]interface{}{"customerId": id})
			return utils.SendResponse(c, false, "No address found", nil, http.StatusNoContent)
		} else {
			logger.LogError("Failed to fetch address", err)
			return utils.SendResponse(c, false, "Failed to fetch address", nil, http.StatusInternalServerError)
		}
	}

	// Send success response with address data
	logger.LogInfo("Default address fetched successfully", map[string]interface{}{"customerId": id})
	return utils.SendResponse(c, true, "Default address fetched successfully", address, http.StatusOK)
}

// DeleteAccount handles the deletion of a customer account
func DeleteAccount(c *fiber.Ctx) error {
	// Extract customer ID from the token
	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, http.StatusUnauthorized)
	}

	// Convert the user ID to MongoDB ObjectID
	objID, err := primitive.ObjectIDFromHex(id)
	if err != nil {
		logger.LogError("Invalid user ID: ", err)
		return utils.SendResponse(c, false, "Invalid user ID", nil, http.StatusUnauthorized)
	}

	// Update filter and update data
	filter := bson.M{"_id": objID}
	update := bson.M{"$set": bson.M{"deletedAt": time.Now().UnixMilli()}}

	// Perform the update
	result, err := initializers.CustomerData().UpdateOne(c.Context(), filter, update)
	if err != nil {
		logger.LogError("Failed to delete account: ", err)
		return utils.SendResponse(c, false, "Failed to delete account", nil, http.StatusInternalServerError)
	}

	if result.MatchedCount == 0 {
		logger.LogInfo("Customer not found")
		return utils.SendResponse(c, false, "Customer not found", nil, http.StatusNotFound)
	}

	logger.LogInfo("Account deleted successfully for user ID: " + id)
	return utils.SendResponse(c, true, "Account deleted successfully", nil, http.StatusOK)
}

// UpsertAddress upserts the address for the authenticated user (inserts or updates if exists)
func UpsertAddress(c *fiber.Ctx) error {
	id, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || id == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	var address models.Address

	// Parse the request body into the customer struct
	if err := c.BodyParser(&address); err != nil {
		logger.LogError("Error parsing request body", err)
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	// Set current timestamps for creation and update
	currentTime := time.Now().UnixMilli()
	if address.CreatedAt == 0 {
		address.CreatedAt = currentTime
	}
	address.UpdatedAt = currentTime

	// Check if customer exists and perform an upsert
	objectId, err := primitive.ObjectIDFromHex(id)
	if err != nil {
		logger.LogError("Invalid Customer ID", err)
		return utils.SendResponse(c, false, "Invalid Customer ID", nil, fiber.StatusBadRequest)
	}

	//convert address to address list

	addressList := []models.Address{address}
	// Upsert operation: update if exists, create if not
	filter := bson.M{"_id": objectId}
	update := bson.M{
		"$set": bson.M{
			"address_list": addressList,
			"updated_at":   address.UpdatedAt,
		},
	}

	// Execute upsert
	_, err = initializers.CustomerData().UpdateOne(c.Context(), filter, update, options.Update().SetUpsert(true))
	if err != nil {
		logger.LogError("Error upserting customer", err)
		return utils.SendResponse(c, false, "Error upserting customer", nil, fiber.StatusInternalServerError)
	}

	// Send success response
	return utils.SendResponse(c, true, "Address updated successfully", address, fiber.StatusOK)
}

// InsertAddress inserts a new address for a customer
func InsertAddress(c *fiber.Ctx) error {
	// Extract User ID from the token
	customerID, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || customerID == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, http.StatusUnauthorized)
	}

	// Define the request struct for the new address
	var newAddress models.Address
	if err := c.BodyParser(&newAddress); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	// Validate that the required fields are present
	if newAddress.Line1 == "" || newAddress.City == "" || newAddress.State == "" || newAddress.Country == "" || newAddress.PostalCode == "" {
		return utils.SendResponse(c, false, "Missing required address fields", nil, http.StatusBadRequest)
	}

	// Set CustomerID and timestamps
	newAddress.CustomerID = customerID
	newAddress.CreatedAt = time.Now().UnixMilli()
	newAddress.UpdatedAt = newAddress.CreatedAt

	// If the address is marked as default, unset other default addresses for this customer
	if newAddress.IsDefault {
		filter := bson.M{"customerId": customerID, "isDefault": true}
		update := bson.M{"$set": bson.M{"isDefault": false}}
		_, err := initializers.AddressData().UpdateMany(context.TODO(), filter, update)
		if err != nil {
			logger.LogError("Failed to unset other default addresses", err)
			return utils.SendResponse(c, false, "Failed to unset other default addresses", nil, http.StatusInternalServerError)
		}
	}

	// Insert the new address into the database
	result, err := initializers.AddressData().InsertOne(context.TODO(), newAddress)
	if err != nil {
		logger.LogError("Failed to insert address", err)
		return utils.SendResponse(c, false, "Failed to insert address", nil, http.StatusInternalServerError)
	}

	// Set the newly generated ID to the address
	if objectID, ok := result.InsertedID.(primitive.ObjectID); ok {
		newAddress.ID = objectID.Hex()
	}

	// Log success message
	logger.LogInfo("Address inserted successfully", map[string]interface{}{"addressId": newAddress.ID})

	// Return success response
	return utils.SendResponse(c, true, "Address inserted successfully", newAddress, http.StatusCreated)
}

// UpdateAddress updates an existing address for a customer
func UpdateAddress(c *fiber.Ctx) error {
	// Extract User ID from the token
	customerID, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || customerID == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, http.StatusUnauthorized)
	}

	// Define the request struct for the updated address
	var updatedAddress models.Address
	if err := c.BodyParser(&updatedAddress); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	// Validate that the required fields are present
	if updatedAddress.ID == "" {
		return utils.SendResponse(c, false, "Address ID is required", nil, http.StatusBadRequest)
	}

	// Set the updatedAt timestamp
	updatedAddress.UpdatedAt = time.Now().UnixMilli()

	// Prepare the filter to find the address by ID and customer ID
	filter := bson.M{
		"_id":        updatedAddress.ID,
		"customerId": customerID,
	}

	// Prepare the update document
	update := bson.M{
		"$set": bson.M{
			"line1":      updatedAddress.Line1,
			"line2":      updatedAddress.Line2,
			"city":       updatedAddress.City,
			"state":      updatedAddress.State,
			"country":    updatedAddress.Country,
			"postalCode": updatedAddress.PostalCode,
			"latitude":   updatedAddress.Latitude,
			"longitude":  updatedAddress.Longitude,
			"isDefault":  updatedAddress.IsDefault,
			"updatedAt":  updatedAddress.UpdatedAt,
		},
	}

	// Execute the update operation
	ctx := context.Background()
	result, err := initializers.AddressData().UpdateOne(ctx, filter, update)
	if err != nil {
		logger.LogError("Error updating address", err)
		return utils.SendResponse(c, false, "Error updating address", nil, http.StatusInternalServerError)
	}

	// Check if any document was modified
	if result.MatchedCount == 0 {
		logger.LogInfo("Address not found or does not belong to the customer", map[string]interface{}{"addressId": updatedAddress.ID, "customerId": customerID})
		return utils.SendResponse(c, false, "Address not found or does not belong to the customer", nil, http.StatusNotFound)
	}

	// Log success message
	logger.LogInfo("Address updated successfully", map[string]interface{}{"addressId": updatedAddress.ID})

	// Return success response
	return utils.SendResponse(c, true, "Address updated successfully", nil, http.StatusOK)
}

// Logout handles user logout
func Logout(c *fiber.Ctx) error {
	// Extract User ID from token
	userID, err := utils.GetUserIdFromToken(c)
	if err != nil || userID == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, http.StatusUnauthorized)
	}

	// Parse FCM Token from the request body
	var requestBody struct {
		FCMToken string `json:"fcmToken" binding:"required"`
	}
	if err := c.BodyParser(&requestBody); err != nil {
		logger.LogError("Invalid request body", err)
		return utils.SendResponse(c, false, "Invalid request body", nil, http.StatusBadRequest)
	}

	// Convert User ID to MongoDB ObjectID
	objID, err := primitive.ObjectIDFromHex(userID)
	if err != nil {
		logger.LogError("Invalid user ID format", err)
		return utils.SendResponse(c, false, "Invalid user ID format", nil, http.StatusBadRequest)
	}

	// Update query to remove the FCM token
	filter := bson.M{"_id": objID}
	update := bson.M{"$pull": bson.M{"fcmTokens": requestBody.FCMToken}}

	// Perform the update operation
	collection := initializers.CustomerData() // Replace with your MongoDB collection
	result, err := collection.UpdateOne(c.Context(), filter, update)
	if err != nil {
		logger.LogError("Failed to remove FCM token", err)
		return utils.SendResponse(c, false, "Failed to remove FCM token", nil, http.StatusInternalServerError)
	}

	// Check if the user was found and updated
	if result.MatchedCount == 0 {
		logger.LogInfo("User  not found")
		return utils.SendResponse(c, false, "User  not found", nil, http.StatusNotFound)
	}

	// Success response
	logger.LogInfo("User  logged out successfully", map[string]interface{}{"userID": userID, "fcmToken": requestBody.FCMToken})
	return utils.SendResponse(c, true, "User  logged out successfully", nil, http.StatusOK)
}

//Admin

// LoginWithGoogle handles Google Sign-In authentication
func LoginWithGoogle(c *fiber.Ctx) error {
	// Parse request body
	var requestBody struct {
		IDToken  string `json:"idToken" binding:"required"`
		Mobile   string `json:"mobile,omitempty"`   // Optional mobile number from Flutter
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

	// Verify the token
	tokenInfo, err := tokenVerifier.Verify(ctx, requestBody.IDToken)
	if err != nil {
		logger.LogError("Invalid Google ID token", err)
		errorMessage := "Invalid Google authentication token"

		// Provide more specific error messages for common issues
		if err.Error() == "email is not verified" {
			errorMessage = "Your Google email is not verified. Please verify your email and try again."
		} else if err.Error() == "token is expired" {
			errorMessage = "Your authentication token has expired. Please sign in again."
		}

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
			name = "Google User" // Fallback name
		}
	}

	if email == "" {
		logger.LogError("Email not found in Google token", nil)
		return utils.SendResponse(c, false, "Email not found in Google account", nil, fiber.StatusBadRequest)
	}

	// Check if user exists with this email
	var customer models.Customer
	filter := bson.M{"email": email}
	err = initializers.CustomerData().FindOne(ctx, filter).Decode(&customer)

	// If mobile is provided in the request, use it
	mobile := requestBody.Mobile

	// If mobile is provided, check if it's already linked to another account
	if mobile != "" {
		var existingCustomerWithMobile models.Customer
		mobileFilter := bson.M{"mobile": mobile}
		mobileErr := initializers.CustomerData().FindOne(ctx, mobileFilter).Decode(&existingCustomerWithMobile)

		if mobileErr == nil {
			// Mobile number is already registered
			if existingCustomerWithMobile.Email != email {
				// Mobile is linked to a different email
				logger.LogInfo("Mobile number already linked to another account",
					map[string]interface{}{
						"mobile":         mobile,
						"existing_email": existingCustomerWithMobile.Email,
						"new_email":      email,
					})
				return utils.SendResponse(c, false,
					"This mobile number is already linked to another account. Please use a different mobile number.",
					nil, fiber.StatusConflict)
			}
			// If mobile is linked to the same email, we'll continue with the flow
		}
	}

	if err == mongo.ErrNoDocuments {
		// User doesn't exist, create a new one with Google info
		logger.LogInfo("Creating new user with Google account", map[string]interface{}{"email": email})

		// Create a new customer with Google info
		currentTime := time.Now().UnixMilli()

		// Split name into first and last name (simple approach)
		nameParts := utils.SplitName(name)
		firstName := nameParts[0]
		lastName := ""
		if len(nameParts) > 1 {
			lastName = nameParts[1]
		}

		newCustomer := models.Customer{
			Email:       email,
			GoogleID:    googleID,
			FirstName:   firstName,
			LastName:    lastName,
			DisplayName: name,
			Mobile:      mobile, // May be empty
			Status:      "ACTIVE",
			AuthMethod:  "google",
			FcmToken:    requestBody.FCMToken, // Optional FCM token
			CreatedAt:   currentTime,
			UpdatedAt:   currentTime,
		}

		// Insert the new customer
		result, err := initializers.CustomerData().InsertOne(ctx, newCustomer)
		if err != nil {
			logger.LogError("Failed to create customer with Google account", err)
			return utils.SendResponse(c, false, "Failed to create account", nil, fiber.StatusInternalServerError)
		}

		// Get the inserted ID
		if oid, ok := result.InsertedID.(primitive.ObjectID); ok {
			newCustomer.ID = oid.Hex()
		}

		// If mobile is not provided, return MOBILE_NOT_FOUND
		if mobile == "" {
			logger.LogInfo("Mobile number not provided for new Google user", map[string]interface{}{"email": email})
			return utils.SendResponse(c, true, "MOBILE_NOT_FOUND", fiber.Map{
				"email": email,
				"name":  name,
			}, fiber.StatusOK)
		}

		// If mobile is provided, generate token and return success
		token, err := generate.TokenGeneratorfunc(newCustomer.ID)
		if err != nil {
			logger.LogError("Failed to generate token", err)
			return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
		}

		// Return success with token
		return utils.SendResponse(c, true, "Login successful", fiber.Map{
			"customer": newCustomer,
			"token":    token,
		}, fiber.StatusOK)
	} else if err != nil {
		// Database error
		logger.LogError("Database error while checking for existing user", err)
		return utils.SendResponse(c, false, "Error checking user account", nil, fiber.StatusInternalServerError)
	}

	// User exists, update Google ID if not set also send FCM token if provided

	update := bson.M{
		"$set": bson.M{
			"google_id":   googleID,
			"auth_method": "google",
			"fcm_token":   requestBody.FCMToken, // Optional FCM token
			"updated_at":  time.Now().UnixMilli(),
		},
	}

	_, err = initializers.CustomerData().UpdateOne(ctx, filter, update)
	if err != nil {
		logger.LogError("Failed to update Google ID for existing user", err)
		// Continue anyway as this is not critical
	}

	// Check if mobile number exists
	if customer.Mobile == "" && mobile == "" {
		// No mobile number, return MOBILE_NOT_FOUND
		logger.LogInfo("Mobile number not found for existing Google user", map[string]interface{}{"email": email})
		return utils.SendResponse(c, true, "MOBILE_NOT_FOUND", fiber.Map{
			"email": email,
			"name":  customer.DisplayName,
		}, fiber.StatusOK)
	} else if customer.Mobile == "" && mobile != "" {
		// Update the mobile number
		update := bson.M{
			"$set": bson.M{
				"mobile":     mobile,
				"updated_at": time.Now().UnixMilli(),
			},
		}

		_, err = initializers.CustomerData().UpdateOne(ctx, filter, update)
		if err != nil {
			logger.LogError("Failed to update mobile number", err)
			return utils.SendResponse(c, false, "Failed to update mobile number", nil, fiber.StatusInternalServerError)
		}

		// Update the customer object
		customer.Mobile = mobile
	}

	// Generate JWT token and return success
	jwtToken, err := generate.TokenGeneratorfunc(customer.ID)
	if err != nil {
		logger.LogError("Failed to generate token", err)
		return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
	}

	// Clean up the customer struct by removing empty string fields
	res, _ := service.FilterNonEmptyFields(customer)

	// Return success with token
	logger.LogInfo("User logged in with Google", map[string]interface{}{"email": email, "ID": customer.ID})
	return utils.SendResponse(c, true, "Login successful", fiber.Map{
		"customer": res,
		"token":    jwtToken,
	}, fiber.StatusOK)
}

// UpdateMobileForGoogle updates the mobile number for a Google-authenticated user
func UpdateMobileForGoogle(c *fiber.Ctx) error {
	// Parse request body
	var requestBody struct {
		Email  string `json:"email" binding:"required"`
		Mobile string `json:"mobile" binding:"required"`
	}

	if err := c.BodyParser(&requestBody); err != nil {
		logger.LogError("Error parsing request body", err)
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	// Validate mobile number
	if len(requestBody.Mobile) != 10 {
		logger.LogError("Invalid mobile number provided", nil)
		return utils.SendResponse(c, false, "Invalid mobile number", nil, fiber.StatusBadRequest)
	}

	// Check if the mobile number is already linked to another account
	mobileFilter := bson.M{"mobile": requestBody.Mobile}
	var existingCustomerWithMobile models.Customer
	mobileErr := initializers.CustomerData().FindOne(c.Context(), mobileFilter).Decode(&existingCustomerWithMobile)

	if mobileErr == nil {
		// Mobile number is already registered
		if existingCustomerWithMobile.Email != "" && existingCustomerWithMobile.Email != requestBody.Email {
			// Mobile is linked to a different email - Return error
			logger.LogInfo("Mobile number already linked to another account",
				map[string]interface{}{
					"mobile":         requestBody.Mobile,
					"existing_email": existingCustomerWithMobile.Email,
					"new_email":      requestBody.Email,
				})
			return utils.SendResponse(c, false,
				fmt.Sprintf("This mobile number is already linked with %s. Please use a different mobile number.",
					existingCustomerWithMobile.Email),
				nil, fiber.StatusConflict)

		} else if existingCustomerWithMobile.Email == "" {
			// Mobile exists but no email is associated with it
			// Update this account with the provided email and merge with Gmail account
			logger.LogInfo("Merging Gmail account with existing mobile account",
				map[string]interface{}{
					"mobile":    requestBody.Mobile,
					"new_email": requestBody.Email,
				})

			// First, find the Gmail account that was created
			emailFilter := bson.M{"email": requestBody.Email}
			var gmailCustomer models.Customer
			gmailErr := initializers.CustomerData().FindOne(c.Context(), emailFilter).Decode(&gmailCustomer)
			
			if gmailErr == nil {
				// Gmail account exists, merge the data and delete the Gmail-only record
				obj, e := primitive.ObjectIDFromHex(existingCustomerWithMobile.ID)
				if e != nil {
					logger.LogError("Invalid ObjectID for existing customer", e)
					return utils.SendResponse(c, false, "Something went wrong with this account", nil, fiber.StatusBadRequest)
				}

				// Update the mobile account with Gmail account data
				updateExistingFilter := bson.M{"_id": obj}
				updateExisting := bson.M{
					"$set": bson.M{
						"email":        requestBody.Email,
						"google_id":    gmailCustomer.GoogleID,
						"first_name":   gmailCustomer.FirstName,
						"last_name":    gmailCustomer.LastName,
						"display_name": gmailCustomer.DisplayName,
						"auth_method":  gmailCustomer.AuthMethod,
						"fcm_token":    gmailCustomer.FcmToken,
						"updated_at":   time.Now().UnixMilli(),
					},
				}

				_, err := initializers.CustomerData().UpdateOne(c.Context(), updateExistingFilter, updateExisting)
				if err != nil {
					logger.LogError("Failed to merge Gmail account with mobile account", err)
					return utils.SendResponse(c, false, "Failed to update account", nil, fiber.StatusInternalServerError)
				}

				// Delete the Gmail-only record to avoid duplicates
				gmailObjID, e := primitive.ObjectIDFromHex(gmailCustomer.ID)
				if e == nil {
					deleteFilter := bson.M{"_id": gmailObjID}
					_, deleteErr := initializers.CustomerData().DeleteOne(c.Context(), deleteFilter)
					if deleteErr != nil {
						logger.LogError("Failed to delete duplicate Gmail record", deleteErr)
						// Continue anyway as the main update was successful
					} else {
						logger.LogInfo("Deleted duplicate Gmail record", map[string]interface{}{
							"deleted_id": gmailCustomer.ID,
							"email":      requestBody.Email,
						})
					}
				}

				// Update the customer object with merged data
				existingCustomerWithMobile.Email = requestBody.Email
				existingCustomerWithMobile.GoogleID = gmailCustomer.GoogleID
				existingCustomerWithMobile.FirstName = gmailCustomer.FirstName
				existingCustomerWithMobile.LastName = gmailCustomer.LastName
				existingCustomerWithMobile.DisplayName = gmailCustomer.DisplayName
				existingCustomerWithMobile.AuthMethod = gmailCustomer.AuthMethod
				existingCustomerWithMobile.FcmToken = gmailCustomer.FcmToken
				existingCustomerWithMobile.UpdatedAt = time.Now().UnixMilli()
			} else {
				// Gmail account doesn't exist, just update with email
				obj, e := primitive.ObjectIDFromHex(existingCustomerWithMobile.ID)
				if e != nil {
					logger.LogError("Invalid ObjectID for existing customer", e)
					return utils.SendResponse(c, false, "Something went wrong with this account", nil, fiber.StatusBadRequest)
				}

				updateExistingFilter := bson.M{"_id": obj}
				updateExisting := bson.M{
					"$set": bson.M{
						"email":      requestBody.Email,
						"updated_at": time.Now().UnixMilli(),
					},
				}

				_, err := initializers.CustomerData().UpdateOne(c.Context(), updateExistingFilter, updateExisting)
				if err != nil {
					logger.LogError("Failed to update existing account with email", err)
					return utils.SendResponse(c, false, "Failed to update account", nil, fiber.StatusInternalServerError)
				}

				existingCustomerWithMobile.Email = requestBody.Email
				existingCustomerWithMobile.UpdatedAt = time.Now().UnixMilli()
			}

			// Generate token for the merged/updated account
			token, err := generate.TokenGeneratorfunc(existingCustomerWithMobile.ID)
			if err != nil {
				logger.LogError("Failed to generate token", err)
				return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
			}

			// Clean up the customer struct by removing empty string fields
			res, _ := service.FilterNonEmptyFields(existingCustomerWithMobile)

			// Return success with token
			logger.LogInfo("Account merged successfully", map[string]interface{}{
				"email":  requestBody.Email,
				"mobile": requestBody.Mobile,
			})
			return utils.SendResponse(c, true, "Account updated successfully", fiber.Map{
				"customer": res,
				"token":    token,
			}, fiber.StatusOK)

		} else if existingCustomerWithMobile.Email == requestBody.Email {
			// Mobile is already linked to the same email - just return the existing account
			logger.LogInfo("Mobile number already linked to this email", map[string]interface{}{
				"email":  requestBody.Email,
				"mobile": requestBody.Mobile,
			})

			// Generate token for the existing account
			token, err := generate.TokenGeneratorfunc(existingCustomerWithMobile.ID)
			if err != nil {
				logger.LogError("Failed to generate token", err)
				return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
			}

			// Clean up the customer struct by removing empty string fields
			res, _ := service.FilterNonEmptyFields(existingCustomerWithMobile)

			// Return success with token
			return utils.SendResponse(c, true, "Login successful", fiber.Map{
				"customer": res,
				"token":    token,
			}, fiber.StatusOK)
		}
	}

	// If mobile number doesn't exist, find the user by email and update mobile
	filter := bson.M{"email": requestBody.Email}
	var customer models.Customer
	err := initializers.CustomerData().FindOne(c.Context(), filter).Decode(&customer)
	if err != nil {
		if err == mongo.ErrNoDocuments {
			logger.LogInfo("User not found with email", map[string]interface{}{"email": requestBody.Email})
			return utils.SendResponse(c, false, "User not found", nil, fiber.StatusNotFound)
		}
		logger.LogError("Database error while finding user", err)
		return utils.SendResponse(c, false, "Error finding user account", nil, fiber.StatusInternalServerError)
	}

	// Update the mobile number
	update := bson.M{
		"$set": bson.M{
			"mobile":     requestBody.Mobile,
			"updated_at": time.Now().UnixMilli(),
		},
	}

	_, err = initializers.CustomerData().UpdateOne(c.Context(), filter, update)
	if err != nil {
		logger.LogError("Failed to update mobile number", err)
		return utils.SendResponse(c, false, "Failed to update mobile number", nil, fiber.StatusInternalServerError)
	}

	// Generate token
	token, err := generate.TokenGeneratorfunc(customer.ID)
	if err != nil {
		logger.LogError("Failed to generate token", err)
		return utils.SendResponse(c, false, "Failed to generate authentication token", nil, fiber.StatusInternalServerError)
	}

	// Update the customer object
	customer.Mobile = requestBody.Mobile

	// Clean up the customer struct by removing empty string fields
	res, _ := service.FilterNonEmptyFields(customer)

	// Return success with token
	logger.LogInfo("Mobile number updated for Google user", map[string]interface{}{"email": requestBody.Email, "mobile": requestBody.Mobile})
	return utils.SendResponse(c, true, "Mobile number updated successfully", fiber.Map{
		"customer": res,
		"token":    token,
	}, fiber.StatusOK)
}

func SendAdminOtp(c *fiber.Ctx) error {
	var requestBody struct {
		Mobile string `json:"mobile" binding:"required"`
	}
	if err := c.BodyParser(&requestBody); err != nil {
		logger.LogError("Error parsing request body", err)
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	mobile := requestBody.Mobile

	// Validate mobile number
	if len(mobile) != 10 {
		logger.LogError("Invalid mobile number provided", nil)
		return utils.SendResponse(c, false, "Invalid mobile number", nil, fiber.StatusBadRequest)
	}

	var admin models.Vendor
	// Check roll == admin
	var option = bson.M{"mobile": mobile, "role": "admin"}
	errFind := initializers.VendorCollection().FindOne(c.Context(), option).Decode(&admin)
	if errFind == mongo.ErrNoDocuments {
		logger.LogError("No admin found with this mobile number", errFind)
		return utils.SendResponse(c, false, "You are not a admin", nil, fiber.StatusNoContent)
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
func VerifyAdminOtp(c *fiber.Ctx) error {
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
	filter := bson.M{"mobile": loginRequest.Mobile, "role": "admin"}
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
