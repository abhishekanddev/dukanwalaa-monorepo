
package utils

import (
	"strings"
)

// Contains checks if a slice contains the given element
// Works with any comparable type (string, int, etc.)
func Contains[T comparable](slice []T, element T) bool {
    for _, item := range slice {
        if item == element {
            return true
        }
    }
    return false
}

// SplitName splits a full name into first and last name parts
// Returns an array where the first element is the first name
// and the second element (if present) is the last name
func SplitName(fullName string) []string {
	// Trim any extra spaces
	fullName = strings.TrimSpace(fullName)
	
	// Split the name by spaces
	parts := strings.Split(fullName, " ")
	
	// If there's only one part, return it as the first name
	if len(parts) == 1 {
		return []string{parts[0]}
	}
	
	// Otherwise, first part is first name, the rest combined is last name
	firstName := parts[0]
	lastName := strings.Join(parts[1:], " ")
	
	return []string{firstName, lastName}
}

