package utils

import (

	"regexp"
)

func ExtractForOTPLessError(errMsg string) string {
	pattern := `\"message\"\s*:\s*\"([^\"]+)\"`
	re := regexp.MustCompile(pattern)
	matches := re.FindStringSubmatch(errMsg)

	if len(matches) > 1 {
		return matches[1] // Extracted message
	}
	return "An unexpected error occurred"
}
