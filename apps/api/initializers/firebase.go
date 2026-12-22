package initializers

import (
	"context"
	"os"

	firebase "firebase.google.com/go"
	"github.com/dukannwalaa/customer-api/logger"
	"google.golang.org/api/option"
)

var FirebaseApp *firebase.App

// InitFirebase initializes Firebase using FIREBASE_CREDENTIALS_JSON (preferred for serverless)
// or falls back to FIREBASE_CRED_PATH / local firebase_cred.json.
func InitFirebase() {
	var opt option.ClientOption

	if credJSON := os.Getenv("FIREBASE_CREDENTIALS_JSON"); credJSON != "" {
		opt = option.WithCredentialsJSON([]byte(credJSON))
	} else {
		credPath := os.Getenv("FIREBASE_CRED_PATH")
		if credPath == "" {
			credPath = "firebase_cred.json"
		}
		if _, err := os.Stat(credPath); err != nil {
			logger.LogError("Firebase credentials not configured (set FIREBASE_CREDENTIALS_JSON or provide firebase_cred.json)", err)
			return
		}
		opt = option.WithCredentialsFile(credPath)
	}

	app, err := firebase.NewApp(context.Background(), nil, opt)
	if err != nil {
		logger.LogError("Failed to initialize Firebase", err)
		return
	}
	FirebaseApp = app
}
