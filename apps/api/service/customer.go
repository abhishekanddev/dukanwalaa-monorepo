package service

import (
	"context"
	"fmt"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/models"
)

func GetCustomersByPostalCode(ctx context.Context, postalCode string) ([]models.Customer, error) {
	pool := initializers.GetDB()
	if pool == nil {
		return nil, fmt.Errorf("database not initialized")
	}

	query := `SELECT ` + db.CustomerColumns + ` FROM customers
		WHERE EXISTS (
			SELECT 1 FROM jsonb_array_elements(address_list) AS addr
			WHERE addr->>'postalCode' = $1
		)
		OR EXISTS (
			SELECT 1 FROM addresses a WHERE a.customer_id = customers.id AND a.postal_code = $1
		)`
	rows, err := pool.Query(ctx, query, postalCode)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var customers []models.Customer
	for rows.Next() {
		c, err := db.ScanCustomer(rows)
		if err != nil {
			continue
		}
		customers = append(customers, c)
	}
	return customers, rows.Err()
}
