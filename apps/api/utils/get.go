package utils

import (
	"context"
	"errors"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
)

func GetVendorByID(vendorID string) (models.Vendor, error) {
	pool := initializers.GetDB()
	if pool == nil {
		return models.Vendor{}, errors.New("database not initialized")
	}
	query := `SELECT ` + db.VendorColumns + ` FROM vendors WHERE id = $1`
	vendor, err := db.ScanVendor(pool.QueryRow(context.Background(), query, vendorID))
	if err != nil {
		logger.LogError("loading vendor error", err)
		return models.Vendor{}, err
	}
	return vendor, nil
}

func GetCustomerByID(customerID string) (models.Customer, error) {
	pool := initializers.GetDB()
	if pool == nil {
		return models.Customer{}, errors.New("database not initialized")
	}
	query := `SELECT ` + db.CustomerColumns + ` FROM customers WHERE id = $1`
	customer, err := db.ScanCustomer(pool.QueryRow(context.Background(), query, customerID))
	if err != nil {
		logger.LogError("loading customer error", err)
		return models.Customer{}, err
	}
	return customer, nil
}

func GetAdminByID(adminID string) (models.Vendor, error) {
	pool := initializers.GetDB()
	if pool == nil {
		return models.Vendor{}, errors.New("database not initialized")
	}
	query := `SELECT ` + db.VendorColumns + ` FROM vendors WHERE id = $1 AND role = 'admin'`
	admin, err := db.ScanVendor(pool.QueryRow(context.Background(), query, adminID))
	if err != nil {
		logger.LogError("loading admin error", err)
		return models.Vendor{}, err
	}
	return admin, nil
}

func GetAllAdmins() ([]models.Vendor, error) {
	pool := initializers.GetDB()
	if pool == nil {
		return nil, errors.New("database not initialized")
	}
	query := `SELECT ` + db.VendorColumns + ` FROM vendors WHERE role = 'admin'`
	rows, err := pool.Query(context.Background(), query)
	if err != nil {
		logger.LogError("loading admins error", err)
		return nil, err
	}
	defer rows.Close()

	var admins []models.Vendor
	for rows.Next() {
		v, err := db.ScanVendor(rows)
		if err != nil {
			logger.LogError("decoding admins error", err)
			return nil, err
		}
		admins = append(admins, v)
	}
	return admins, rows.Err()
}
