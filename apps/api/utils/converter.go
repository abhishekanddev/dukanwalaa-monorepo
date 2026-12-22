package utils

import (
	"fmt"
	"strings"
)

// FloatToString converts a float64 to a string with two decimal points
func FloatToString(value float64) string {
	return fmt.Sprintf("%.2f", value)
}

func SplitAndTrim(s, sep string) []string {

    parts := strings.Split(s, sep)

    for i := range parts {

        parts[i] = strings.TrimSpace(parts[i])

    }

    return parts

}
