package service

import (
	"context"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/models"
	"go.mongodb.org/mongo-driver/bson"
)

func GetCustomersByPostalCode(ctx context.Context, postalCode string) ([]models.Customer, error) {
	var customers []models.Customer

	filter := bson.M{
		"address_list.postalCode": postalCode,
	}

	cursor, err := initializers.CustomerData().Find(ctx, filter)
	if err != nil {
		return nil, err
	}
	defer cursor.Close(ctx)

	for cursor.Next(ctx) {
		var customer models.Customer
		if err := cursor.Decode(&customer); err != nil {
			continue
		}
		customers = append(customers, customer)
	}

	return customers, nil
}
