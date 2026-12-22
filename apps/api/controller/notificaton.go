package controller

import (
	"context"
	"errors"
	"fmt"
	"net/http"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5"
)

var FCMService *service.FCMService

// Notify handles sending notifications
func Notify(c *fiber.Ctx) error {
	var notification models.Notification
	if err := c.BodyParser(&notification); err != nil {
		logger.LogError("Error parsing notification request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, http.StatusBadRequest)
	}

	if err := validateNotification(notification); err != nil {
		logger.LogError("Invalid notification data", err)
		return utils.SendResponse(c, false, "Invalid notification data: "+err.Error(), nil, http.StatusBadRequest)
	}

	if err := FCMService.SendNotification(notification); err != nil {
		logger.LogError("Failed to send notification", err)
		return utils.SendResponse(c, false, "Failed to send notification", nil, http.StatusInternalServerError)
	}

	logger.LogInfo("Notification sent successfully", map[string]interface{}{"notification": notification})
	return utils.SendResponse(c, true, "Notification sent successfully", notification, http.StatusOK)
}

// SendNotificationToCustomer allows a vendor to send a notification to a customer
func SendNotificationToCustomer(c *fiber.Ctx) error {
	var request struct {
		Title      string `json:"title" binding:"required"`
		Body       string `json:"body" binding:"required"`
		CustomerID string `json:"customerId" binding:"required"`
		ImageURL   string `json:"imageURL"`
	}

	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Error parsing notification request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, http.StatusBadRequest)
	}

	customer, err := utils.GetCustomerByID(request.CustomerID)
	if err != nil {
		logger.LogError("Customer not found", err)
		return utils.SendResponse(c, false, "Customer not found", nil, http.StatusNotFound)
	}
	logger.LogInfo("Customer fcm token - " + customer.FcmToken)

	notification := models.Notification{
		Title:       request.Title,
		Body:        request.Body,
		Token:       customer.FcmToken,
		RecipientID: request.CustomerID,
		CreatedAt:   utils.GetCurrentTimestamp(),
		UpdatedAt:   utils.GetCurrentTimestamp(),
		Status:      "pending",
	}

	if err := FCMService.SendNotification(notification); err != nil {
		logger.LogError("Failed to send notification", err)
		return utils.SendResponse(c, false, "Failed to send notification", nil, http.StatusInternalServerError)
	}

	logger.LogInfo("Notification sent successfully", map[string]interface{}{"notification": notification})
	return utils.SendResponse(c, true, "Notification sent successfully", nil, http.StatusOK)
}

func validateNotification(notification models.Notification) error {
	if notification.Title == "" {
		return fmt.Errorf("title is required")
	}
	if notification.Body == "" {
		return fmt.Errorf("body is required")
	}
	return nil
}

// SendNotificationToVendor allows a customer to send a notification to a vendor
func SendNotificationToVendor(c *fiber.Ctx) error {
	var request struct {
		Title    string `json:"title" binding:"required"`
		Body     string `json:"body" binding:"required"`
		VendorID string `json:"vendorId" binding:"required"`
	}

	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Error parsing notification request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, http.StatusBadRequest)
	}

	vendor, err := utils.GetVendorByID(request.VendorID)
	if err != nil {
		logger.LogError("Vendor not found", err)
		return utils.SendResponse(c, false, "Vendor not found", nil, http.StatusNotFound)
	}
	logger.LogInfo("Vendor FCM token - " + vendor.FcmToken)

	notification := models.Notification{
		Title:       request.Title,
		Body:        request.Body,
		Token:       vendor.FcmToken,
		RecipientID: request.VendorID,
		CreatedAt:   utils.GetCurrentTimestamp(),
		UpdatedAt:   utils.GetCurrentTimestamp(),
		Status:      "pending",
	}

	if err := FCMService.SendNotification(notification); err != nil {
		logger.LogError("Failed to send notification", err)
		return utils.SendResponse(c, false, "Failed to send notification", nil, http.StatusInternalServerError)
	}

	logger.LogInfo("Notification sent successfully", map[string]interface{}{"notification": notification})
	return utils.SendResponse(c, true, "Notification sent successfully", nil, http.StatusOK)
}

func getVendorByID(vendorID string) (models.Vendor, error) {
	pool := initializers.GetDB()
	if pool == nil {
		return models.Vendor{}, errors.New("database not initialized")
	}
	vendor, err := db.ScanVendor(pool.QueryRow(context.Background(), `SELECT `+db.VendorColumns+` FROM vendors WHERE id = $1`, vendorID))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return models.Vendor{}, errors.New("vendor not found")
		}
		return models.Vendor{}, err
	}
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

	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Error parsing multiple notification request body", err)
		return utils.SendResponse(c, false, "Failed to parse request body", nil, http.StatusBadRequest)
	}

	if len(request.CustomerIds) == 0 {
		return utils.SendResponse(c, false, "Customer IDs are required", nil, http.StatusBadRequest)
	}

	var invalidIds []string
	for _, id := range request.CustomerIds {
		customer, err := utils.GetCustomerByID(id)
		if err != nil {
			logger.LogError("Customer not found", err)
			return utils.SendResponse(c, false, fmt.Sprintf("Customer with ID %s not found", id), nil, http.StatusNotFound)
		}
		logger.LogInfo("Customer FCM token - " + customer.FcmToken)
		if customer.FcmToken == "" {
			logger.LogError("Customer FCM token is empty", nil)
		}
		notification := models.Notification{
			Title:       request.Title,
			Body:        request.Body,
			Token:       customer.FcmToken,
			RecipientID: id,
			CreatedAt:   utils.GetCurrentTimestamp(),
			UpdatedAt:   utils.GetCurrentTimestamp(),
			Status:      "pending",
			ImageURL:    request.ImageURL,
			Data:        request.Data,
		}
		if err := FCMService.SendNotification(notification); err != nil {
			logger.LogError("Failed to send notification", err)
			invalidIds = append(invalidIds, id)
		}
		logger.LogInfo("Notification sent successfully to customer", map[string]interface{}{
			"customerId":   id,
			"notification": notification,
		})
	}

	return utils.SendResponse(c, true, "Notifications sent successfully", map[string]interface{}{
		"sentTokens": len(request.CustomerIds),
		"invalidIds": invalidIds,
		"message":    "Notifications sent successfully to all valid customers",
	}, http.StatusOK)
}
