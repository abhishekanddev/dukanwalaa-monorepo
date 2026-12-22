package utils

import (
	"context"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
)

func GetVendorByID(vendorID string) (models.Vendor, error) {
	// Get the vendor object from the database
	objID, err := primitive.ObjectIDFromHex(vendorID)
	if err != nil {
		logger.LogError("invalid vendor ID123", err)
		return models.Vendor{}, err
	}
	var vendor models.Vendor
	err = initializers.VendorCollection().FindOne(context.TODO(), bson.M{"_id": objID}).Decode(&vendor)

	if err != nil {
		logger.LogError("loading vendor error", err)
	}
	return vendor, nil
}
func GetCustomerByID(customerID string) (models.Customer, error) {
	// Get the vendor object from the database
	objID, _ := primitive.ObjectIDFromHex(customerID)
	var customer models.Customer
	err := initializers.CustomerData().FindOne(context.TODO(), bson.M{"_id": objID}).Decode(&customer)

	if err != nil {
		logger.LogError("loading customer error", err)
	}
	return customer, nil
}

func GetAdminByID(adminID string) (models.Vendor, error) {
	// Get the vendor object from the database
	objID, _ := primitive.ObjectIDFromHex(adminID)
	var admin models.Vendor
	err := initializers.VendorCollection().FindOne(context.TODO(), bson.M{"_id": objID}).Decode(&admin)
	if admin.Role == "admin" {
		return admin, nil
	}

	if err != nil {
		logger.LogError("loading admin error", err)
	}
	return admin, nil
}

func GetAllAdmins() ([]models.Vendor, error) {
	// Get all admins from the database
	var admins []models.Vendor
	cursor, err := initializers.VendorCollection().Find(context.TODO(), bson.M{"role": "admin"})
	if err != nil {
		logger.LogError("loading admins error", err)
		return nil, err
	}
	err = cursor.All(context.TODO(), &admins)
	if err != nil {
		logger.LogError("decoding admins error", err)
		return nil, err
	}
	return admins, nil
}

