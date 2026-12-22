package utils

import (
	"reflect"
)

// CleanStruct removes empty string fields from the struct.
func CleanStruct(input interface{}) interface{} {
	v := reflect.ValueOf(input)
	if v.Kind() == reflect.Ptr {
		v = v.Elem()
	}

	// Check if it's a struct, if not return as is
	if v.Kind() != reflect.Struct {
		return input
	}

	// Create a new struct to hold cleaned fields
	newStruct := reflect.New(v.Type()).Elem()

	// Iterate over struct fields
	for i := 0; i < v.NumField(); i++ {
		fieldValue := v.Field(i)

		// Skip empty string fields
		if fieldValue.Kind() == reflect.String && fieldValue.String() == "" {
			continue
		}

		// Set field in new struct
		newStruct.Field(i).Set(fieldValue)
	}

	return newStruct.Interface()
}


