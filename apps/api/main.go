package main

import (
	"os"

	"github.com/dukannwalaa/customer-api/app"
	"github.com/dukannwalaa/customer-api/logger"
)

func main() {
	fiberApp := app.NewFiberApp()

	port := os.Getenv("PORT")
	if port == "" {
		port = ":4040"
	}
	if port[0] != ':' {
		port = ":" + port
	}

	logger.LogInfo("Starting server", map[string]interface{}{
		"port": port,
	})

	if err := fiberApp.Listen(port); err != nil {
		logger.LogError("Error starting server", err)
		os.Exit(1)
	}
}
