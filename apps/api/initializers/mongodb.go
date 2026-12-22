package initializers

import (
	"context"
	"fmt"
	"os"
	"sync"
	"time"

	"github.com/dukannwalaa/customer-api/logger"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

var (
	client *mongo.Client
	once   sync.Once
)

// InitMongoDB initializes the MongoDB client with bounded connection timeouts for serverless cold starts.
func InitMongoDB() *mongo.Client {
	once.Do(func() {
		// Prefer Vercel Marketplace's MONGODB_URI over legacy MONGO_URI.
		mongoURI := os.Getenv("MONGODB_URI")
		if mongoURI == "" {
			mongoURI = os.Getenv("MONGO_URI")
		}
		if mongoURI == "" {
			logger.LogError("Neither MONGODB_URI nor MONGO_URI environment variable is set", nil)
			return
		}

		ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()

		serverAPI := options.ServerAPI(options.ServerAPIVersion1)
		opts := options.Client().ApplyURI(mongoURI).SetServerAPIOptions(serverAPI)
		var err error
		client, err = mongo.Connect(ctx, opts)
		if err != nil {
			logger.LogError("Failed to connect to MongoDB", err)
			return
		}

		if err := client.Database("dukannWalaa").RunCommand(ctx, bson.D{{Key: "ping", Value: 1}}).Err(); err != nil {
			logger.LogError("Failed to ping MongoDB", err)
			return
		}

		fmt.Println("Pinged your deployment. You successfully connected to MongoDB!")
	})

	return client
}

// CustomerData returns the customer collection
func CustomerData() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("customer")
}

// AddressData returns the address collection
func AddressData() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("address")
}

// ProductCollection returns the product collection
func ProductCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("product")
}

// OrderData returns the order collection
func OrderCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("order")
}

// DashboardData returns the order collection
func DashboardCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("dashboard")
}

// VendorData returns the order collection
func CategoryCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("category")
}

// Cart returns the order collection
func CartCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("cart")
}


// Banner returns the order collection
func BannerCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("banner")
}

// ======================================================================================Vendor========================================================================================

// VendorCollection returns the order collection
func VendorCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("vendors")
}



// ======================================================================================Payment========================================================================================

// PaymentCollection returns the order collection
func PaymentCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("payments")
}

// WebhookCollection returns the order collection
func WebhookCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("webhook")
}

// Coupon Collection 
func CouponCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("coupon")
}

func CouponUsageCollection() *mongo.Collection {
	return InitMongoDB().Database("dw-database").Collection("coupon-usage")
}