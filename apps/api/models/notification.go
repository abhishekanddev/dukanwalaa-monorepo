package models

// Notification represents a notification to be sent to a user
type Notification struct {
	Title       string `json:"title"`        // Title of the notification
	Body        string `json:"body"`         // Body content of the notification
	ImageURL   string `json:"imageURL"`     // URL of the image to be displayed in the notification
	Token       string `json:"token"`        // FCM Token of the recipient
	RecipientID string `json:"recipientId"`  // ID of the recipient (user)
	CreatedAt   int64  `json:"createdAt"`    // Timestamp when the notification was created
	UpdatedAt   int64  `json:"updatedAt"`    // Timestamp when the notification was last updated
	Status      string `json:"status"`       // Status of the notification (e.g., sent, failed)
	Data        map[string]string `json:"data"`  // Add this field

}