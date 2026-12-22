package app

import (
	"fmt"
	"os"
	"path/filepath"
	"sync"
	"time"

	"github.com/dukannwalaa/customer-api/controller"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/middleware"
	"github.com/dukannwalaa/customer-api/routes"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/limiter"
	"github.com/joho/godotenv"
)

var (
	initOnce     sync.Once
	fiberAppOnce sync.Once
	cachedApp    *fiber.App
)

// Initialize loads optional local .env configuration and initializes external clients once.
func Initialize() {
	initOnce.Do(func() {
		logger.InitLogger()

		// Optional .env loading for local development; production platforms inject env vars directly.
		configPath := filepath.Join("config", ".env")
		if err := godotenv.Load(configPath); err != nil {
			_ = godotenv.Load()
		}

		initializers.InitFirebase()
		initializers.InitPostgres()

		awsAccessKey := firstNonEmptyEnv("S3_ACCESS_KEY", "AWS_ACCESS_KEY")
		awsSecretKey := firstNonEmptyEnv("S3_SECRET_KEY", "AWS_SECRET_KEY")
		awsRegion := firstNonEmptyEnv("S3_REGION", "AWS_REGION")
		if awsAccessKey != "" && awsSecretKey != "" && awsRegion != "" {
			if err := utils.InitAWS(awsAccessKey, awsSecretKey, awsRegion); err != nil {
				logger.LogError("Error initializing AWS", err)
			}
		} else {
			logger.LogInfo("AWS S3 credentials not fully configured; file upload endpoints will be unavailable", nil)
		}

		logger.LogInfo("Initialization complete", nil)
	})
}

func firstNonEmptyEnv(keys ...string) string {
	for _, k := range keys {
		if v := os.Getenv(k); v != "" {
			return v
		}
	}
	return ""
}

// NewFiberApp returns a singleton configured Fiber application shared by both local server and Vercel handler.
func NewFiberApp() *fiber.App {
	fiberAppOnce.Do(func() {
		Initialize()

		controller.FCMService = service.NewFCMService(initializers.FirebaseApp)

		fiberApp := fiber.New()
		fiberApp.Use(utils.Cors())
		fiberApp.Use(middleware.ErrorHandlerMiddleware())
		rateLimitMiddleware(fiberApp)
		setupRoutes(fiberApp)

		cachedApp = fiberApp
	})

	return cachedApp
}

func setupRoutes(fiberApp *fiber.App) {
	fiberApp.Get("/", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{
			"status":  "ok",
			"service": "dukanwalaa-api",
			"version": "v1",
		})
	})

	baseRoute := "/api/v1"

	routes.SetupHealthRoutes(fiberApp.Group(baseRoute + "/"))
	storefront := fiberApp.Group(baseRoute + "/storefront")
	storefront.Get("/nearby", controller.GetPublicNearbyStores)
	storefront.Get("/search/all", controller.SearchPublicStorefront)
	storefront.Get("/:vendorId", controller.GetPublicStorefront)
	routes.AuthRoutes(fiberApp.Group(baseRoute + "/auth"))
	routes.SetupProductRoutes(fiberApp.Group(baseRoute + "/product"))
	routes.NotificationRoute(fiberApp.Group(baseRoute + "/notification"))
	routes.SetupDashboardRoutes(fiberApp.Group(baseRoute + "/dashboard"))
	routes.SetupCategoryRoutes(fiberApp.Group(baseRoute + "/category"))
	routes.SetupBannerRoutes(fiberApp.Group(baseRoute + "/banner"))
	routes.SetupOrderRoute(fiberApp.Group(baseRoute + "/order"))
	routes.VendorRoutes(fiberApp.Group(baseRoute + "/vendor"))
	routes.SetupPaymentRoutes(fiberApp.Group(baseRoute + "/payment"))
	routes.SetupCouponRoutes(fiberApp.Group(baseRoute + "/coupon"))
	routes.AdminRoutes(fiberApp.Group(baseRoute + "/admin"))
	routes.SetupFileRoutes(fiberApp.Group(baseRoute + "/file"))
}

func rateLimitMiddleware(fiberApp *fiber.App) {
	logger.LogInfo("Setting up rate limiting middleware", nil)
	fiberApp.Use(limiter.New(limiter.Config{
		KeyGenerator: func(c *fiber.Ctx) string {
			userID, err := utils.GetUserIdFromToken(c)
			if err == nil && userID != "" {
				return fmt.Sprintf("user:%s", userID)
			}
			return c.IP()
		},
		Max:        100,
		Expiration: 1 * time.Minute,
		LimitReached: func(c *fiber.Ctx) error {
			return c.Status(fiber.StatusTooManyRequests).JSON(fiber.Map{
				"success": false,
				"message": "Too many requests, please try again later",
			})
		},
	}))
}
