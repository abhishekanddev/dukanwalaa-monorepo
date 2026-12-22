package service

import (
	"encoding/json"
	"reflect"
)

// FilterNonEmptyFields takes any struct and returns a map of non-empty fields.
func FilterNonEmptyFields(input interface{}) (map[string]interface{}, error) {
	// Marshal the struct to JSON (uses `omitempty` for field filtering)
	inputJSON, err := json.Marshal(input)
	if err != nil {
		return nil, err
	}

	// Unmarshal JSON into a generic map
	var result map[string]interface{}
	err = json.Unmarshal(inputJSON, &result)
	if err != nil {
		return nil, err
	}

	// Remove nil, empty strings, zero values, and empty slices/maps
	for key, value := range result {
		if isEmpty(value) {
			delete(result, key)
		}
	}

	return result, nil
}

// isEmpty checks if a value is considered empty.
func isEmpty(value interface{}) bool {
	if value == nil {
		return true
	}

	v := reflect.ValueOf(value)

	// Check for zero values
	if v.Kind() == reflect.Ptr {
		return v.IsNil()
	}
	if v.Kind() == reflect.String && v.String() == "" {
		return true
	}
	if v.Kind() == reflect.Slice || v.Kind() == reflect.Map {
		return v.Len() == 0
	}
	if v.Kind() == reflect.Int || v.Kind() == reflect.Float64 {
		return v.IsZero()
	}

	// Add more checks as needed for other types
	return false
}
