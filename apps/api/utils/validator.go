package utils

import "regexp"

// Function to validate mobile number format
func IsValidMobile(mobile string) bool {
	// Assuming a 10-digit mobile number format
	re := regexp.MustCompile(`^\d{10}$`)
	return re.MatchString(mobile)
}