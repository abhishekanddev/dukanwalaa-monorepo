package controller

import (
	"context"
	"errors"
	"fmt"
	"net/http"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils" // Import the utils package for response handling
	"github.com/gofiber/fiber/v2"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
)

var FCMService *service.FCMService

// Notify handles sending notifications
func Notify(c *fiber.Ctx) error {
	var notification models.Notification

	// Parse the request body into the notification struct
	if err := c.BodyParser(&notification); err != nil {
		logger.LogError("Error parsing notification request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, http.StatusBadRequest)
	}

	// Validate notification fields
	if err := validateNotification(notification); err != nil {
		logger.LogError("Invalid notification data", err)
		return utils.SendResponse(c, false, "Invalid notification data: "+err.Error(), nil, http.StatusBadRequest)
	}

	// Send the notification using the FCM service
	if err := FCMService.SendNotification(notification); err != nil {
		logger.LogError("Failed to send notification", err)
		return utils.SendResponse(c, false, "Failed to send notification", nil, http.StatusInternalServerError)
	}

	// Log success message
	logger.LogInfo("Notification sent successfully", map[string]interface{}{
		"notification": notification,
	})

	// Return success response
	return utils.SendResponse(c, true, "Notification sent successfully", notification, http.StatusOK)
}

// SendNotificationToCustomer allows a vendor to send a notification to a customer
func SendNotificationToCustomer(c *fiber.Ctx) error {
	// Define the request struct
	var request struct {
		Title      string `json:"title" binding:"required"`
		Body       string `json:"body" binding:"required"`
		CustomerID string `json:"customerId" binding:"required"`
		ImageURL   string `json:"imageURL"`
	}

	// Parse the request body
	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Error parsing notification request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, http.StatusBadRequest)
	}

	// Retrieve the FCM token for the customer using the CustomerID
	customer, err := utils.GetCustomerByID(request.CustomerID)
	if err != nil {
		logger.LogError("Customer not found", err)
		return utils.SendResponse(c, false, "Customer not found", nil, http.StatusNotFound)
	}
	logger.LogInfo("Customer fcm token - " + customer.FcmToken)

	// Create the notification object
	notification := models.Notification{
		Title:       request.Title,
		Body:        request.Body,
		Token:       customer.FcmToken, // Assuming customer.FcmToken holds the FCM token
		RecipientID: request.CustomerID,
		CreatedAt:   utils.GetCurrentTimestamp(),
		UpdatedAt:   utils.GetCurrentTimestamp(),
		Status:      "pending", // Initial status
	}

	// Send the notification using the FCM service
	if err := FCMService.SendNotification(notification); err != nil {
		logger.LogError("Failed to send notification", err)
		return utils.SendResponse(c, false, "Failed to send notification", nil, http.StatusInternalServerError)
	}

	// Log success message
	logger.LogInfo("Notification sent successfully", map[string]interface{}{
		"notification": notification,
	})

	// Return success response
	return utils.SendResponse(c, true, "Notification sent successfully", nil, http.StatusOK)
}

// validateNotification checks if the notification fields are valid
func validateNotification(notification models.Notification) error {
	if notification.Title == "" {
		return fmt.Errorf("title is required")
	}
	if notification.Body == "" {
		return fmt.Errorf("body is required")
	}
	// if notification.RecipientID == "" {
	// 	return fmt.Errorf("recipient ID is required")
	// }
	// Add more validation rules as needed
	return nil
}

// SendNotificationToVendor allows a customer to send a notification to a vendor
func SendNotificationToVendor(c *fiber.Ctx) error {
	// Define the request struct
	var request struct {
		Title    string `json:"title" binding:"required"`
		Body     string `json:"body" binding:"required"`
		VendorID string `json:"vendorId" binding:"required"`
	}

	// Parse the request body
	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Error parsing notification request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, http.StatusBadRequest)
	}

	// Retrieve the FCM token for the vendor using the VendorID
	vendor, err := utils.GetVendorByID(request.VendorID)
	if err != nil {
		logger.LogError("Vendor not found", err)
		return utils.SendResponse(c, false, "Vendor not found", nil, http.StatusNotFound)
	}
	logger.LogInfo("Vendor FCM token - " + vendor.FcmToken)

	// Create the notification object
	notification := models.Notification{
		Title:       request.Title,
		Body:        request.Body,
		Token:       vendor.FcmToken, // Assuming vendor.FcmToken holds the FCM token
		RecipientID: request.VendorID,
		CreatedAt:   utils.GetCurrentTimestamp(),
		UpdatedAt:   utils.GetCurrentTimestamp(),
		Status:      "pending", // Initial status
	}

	// Send the notification using the FCM service
	if err := FCMService.SendNotification(notification); err != nil {
		logger.LogError("Failed to send notification", err)
		return utils.SendResponse(c, false, "Failed to send notification", nil, http.StatusInternalServerError)
	}

	// Log success message
	logger.LogInfo("Notification sent successfully", map[string]interface{}{
		"notification": notification,
	})

	// Return success response
	return utils.SendResponse(c, true, "Notification sent successfully", nil, http.StatusOK)
}

// getVendorByID retrieves a vendor by their ID and returns their FCM token
func getVendorByID(vendorID string) (models.Vendor, error) {
	// Convert the vendorID to a MongoDB ObjectID
	objID, err := primitive.ObjectIDFromHex(vendorID)
	if err != nil {
		return models.Vendor{}, errors.New("invalid vendor ID format")
	}

	// Create a context for the database operation
	ctx := context.Background()

	// Attempt to find the vendor in the database
	var vendor models.Vendor
	err = initializers.VendorCollection().FindOne(ctx, bson.M{"_id": objID}).Decode(&vendor)
	if err != nil {
		if err == mongo.ErrNoDocuments {
			return models.Vendor{}, errors.New("vendor not found")
		}
		return models.Vendor{}, err // Return any other error
	}

	// Return the found vendor
	return vendor, nil
}

// SendNotificationToMultipleCustomers sends a notification to multiple customers based on their IDs
func SendNotificationToMultipleCustomers(c *fiber.Ctx) error {
	var request struct {
		Title       string            `json:"title" binding:"required"`
		Body        string            `json:"body" binding:"required"`
		CustomerIds []string          `json:"customerIds" binding:"required"`
		ImageURL    string            `json:"imageUrl"`
		Data        map[string]string `json:"data"`
	}

	// Parse request body
	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Error parsing multiple notification request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, http.StatusBadRequest)
	}

	// Validate
	if len(request.CustomerIds) == 0 {
		return utils.SendResponse(c, false, "Customer IDs are required", nil, http.StatusBadRequest)
	}

	customerIds := request.CustomerIds
	var invalidIds []string

	// Collect all valid FCM tokens
	for _, id := range customerIds {
		customer, err := utils.GetCustomerByID(id)
		if err != nil {
			logger.LogError("Customer not found", err)
			return utils.SendResponse(c, false, fmt.Sprintf("Customer with ID %s not found", id), nil, http.StatusNotFound)
		}
		logger.LogInfo("Customer FCM token - " + customer.FcmToken)
		if customer.FcmToken == "" {
			logger.LogError("Customer FCM token is empty", nil)
			// return utils.SendResponse(c, false, fmt.Sprintf("Customer with ID %s has no FCM token", id), nil, http.StatusBadRequest)
		}
		// Create the notification object for each customer
		notification := models.Notification{
			Title:       request.Title,
			Body:        request.Body,
			Token:       customer.FcmToken, // Assuming customer.FcmToken holds the FCM token
			RecipientID: id,
			CreatedAt:   utils.GetCurrentTimestamp(),
			UpdatedAt:   utils.GetCurrentTimestamp(),
			Status:      "pending", // Initial status,
			ImageURL:    request.ImageURL,
			Data:        request.Data, // Optional data for deep linking or other purposes
		}
		// Send the notification using the FCM service
		if err := FCMService.SendNotification(notification); err != nil {
			logger.LogError("Failed to send notification", err)
			// Collect invalid IDs for response
			invalidIds = append(invalidIds, id)
			// return utils.SendResponse(c, false, "Failed to send notification to customer "+id, nil, http.StatusInternalServerError)
		}
		logger.LogInfo("Notification sent successfully to customer", map[string]interface{}{
			"customerId":   id,
			"notification": notification,
		})

	}

	return utils.SendResponse(c, true, "Notifications sent successfully", map[string]interface{}{
		"sentTokens": len(customerIds),
		"invalidIds": invalidIds,
		"message":    "Notifications sent successfully to all valid customers",
	}, http.StatusOK)
}
