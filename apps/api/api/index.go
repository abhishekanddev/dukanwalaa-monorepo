package handler

import (
	"net/http"

	"github.com/dukannwalaa/customer-api/app"
	"github.com/gofiber/fiber/v2/middleware/adaptor"
)

// Handler is the Vercel Serverless Function entrypoint for all API routes.
func Handler(w http.ResponseWriter, r *http.Request) {
	adaptor.FiberApp(app.NewFiberApp())(w, r)
}
