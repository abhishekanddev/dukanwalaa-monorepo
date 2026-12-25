package utils

import (
	"os"
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
)

var defaultAllowedOrigins = map[string]bool{
	"http://localhost:5173":            true,
	"http://localhost:8080":            true,
	"http://localhost:8085":            true,
	"http://localhost:8086":            true,
	"http://localhost:8087":            true,
	"http://localhost:8088":            true,
	"http://localhost:8089":            true,
	"http://localhost:8090":            true,
	"https://dukanwalaa.com":           true,
	"https://www.dukanwalaa.com":       true,
	"https://api.dukanwalaa.com":       true,
	"https://admin.dukanwalaa.com":     true,
	"https://superadmin.dukanwalaa.com": true,
	"https://superadmin.dukanwlaa.com": true,
	"https://vendor.dukanwalaa.com":    true,
	"https://customer.dukanwalaa.com":  true,
}

// Cors sets up the CORS middleware for the Fiber app, supporting custom domains,
// Vercel preview/production URLs, and CORS_ALLOWED_ORIGINS overrides.
func Cors() fiber.Handler {
	extraOrigins := map[string]bool{}
	if envOrigins := os.Getenv("CORS_ALLOWED_ORIGINS"); envOrigins != "" {
		for _, origin := range strings.Split(envOrigins, ",") {
			trimmed := strings.TrimSpace(origin)
			if trimmed != "" {
				extraOrigins[trimmed] = true
			}
		}
	}

	return cors.New(cors.Config{
		AllowOriginsFunc: func(origin string) bool {
			if defaultAllowedOrigins[origin] || extraOrigins[origin] {
				return true
			}
			// Allow Vercel deployment and preview URLs, local dev servers, and standalone HTML file previews
			if strings.HasPrefix(origin, "https://") && strings.HasSuffix(origin, ".vercel.app") {
				return true
			}
			if origin == "null" ||
				strings.HasPrefix(origin, "http://localhost:") ||
				strings.HasPrefix(origin, "http://127.0.0.1:") {
				return true
			}
			return false
		},
		AllowMethods:     "GET, POST, PUT, PATCH, DELETE, OPTIONS",
		AllowHeaders:     "Origin, Content-Type, Accept, Authorization",
		AllowCredentials: true,
	})
}
