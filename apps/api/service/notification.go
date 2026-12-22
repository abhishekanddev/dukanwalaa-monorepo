package service

import (
	"context"
	"errors"
	"log"

	firebase "firebase.google.com/go"
	"firebase.google.com/go/messaging"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
)

type FCMService struct {
	Client *messaging.Client
}

func NewFCMService(app *firebase.App) *FCMService {
	if app == nil {
		logger.LogError("Firebase app is nil; FCM notifications disabled", nil)
		return &FCMService{Client: nil}
	}

	client, err := app.Messaging(context.Background())
	if err != nil {
		logger.LogError("Failed to initialize FCM client", err)
		return &FCMService{Client: nil}
	}
	return &FCMService{Client: client}
}

func (f *FCMService) SendNotification(notification models.Notification) error {
	if f == nil || f.Client == nil {
		return errors.New("FCM client is not initialized")
	}

	// Initialize data map if it's nil
	if notification.Data == nil {
		notification.Data = make(map[string]string)
	}

	// Add click action for Android
	notification.Data["click_action"] = "FLUTTER_NOTIFICATION_CLICK"

	// Create the Android config with deeplink handling
	androidConfig := &messaging.AndroidConfig{
		Priority: "high",
		Notification: &messaging.AndroidNotification{
			ClickAction:  "FLUTTER_NOTIFICATION_CLICK",
			Priority:     messaging.PriorityMax,
			DefaultSound: true,
		},
	}

	message := &messaging.Message{
		Data: notification.Data, // Only set data at message level
		Notification: &messaging.Notification{
			Title:    notification.Title,
			Body:     notification.Body,
			ImageURL: notification.ImageURL,
		},
		Android: androidConfig,
		APNS: &messaging.APNSConfig{
			Payload: &messaging.APNSPayload{
				Aps: &messaging.Aps{
					Sound: "default",
				},
			},
			Headers: map[string]string{
				"apns-priority": "10",
			},
		},
		Token: notification.Token,
	}

	_, err := f.Client.Send(context.Background(), message)
	if err != nil {
		log.Printf("Error sending notification: %v", err)
		return err
	}
	log.Println("Notification sent successfully!")
	return nil
}

func NotifyCustomer(customerId string, title string, body string, deepLinkRoute string, data map[string]string) {
	customer, _ := utils.GetCustomerByID(customerId)

	// Merge additional data if provided
	if data == nil {
		data = make(map[string]string)
	}
	data["deepLink"] = "dukanwalaa://app/" + deepLinkRoute
	data["click_action"] = "FLUTTER_NOTIFICATION_CLICK"

	notificationCustomer := models.Notification{
		Title:       title,
		Body:        body,
		Token:       customer.FcmToken,
		RecipientID: customerId,
		CreatedAt:   utils.GetCurrentTimestamp(),
		UpdatedAt:   utils.GetCurrentTimestamp(),
		Data:        data,
	}
	fcmService := NewFCMService(initializers.FirebaseApp)
	if err := fcmService.SendNotification(notificationCustomer); err != nil {
		logger.LogError("Failed to send notification", err)
	}
}
