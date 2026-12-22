package utils

import (
	"math"
	"strings"

	"golang.org/x/text/cases"
	"golang.org/x/text/language"
)

var ones = []string{"", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"}
var tens = []string{"", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"}

func convertLessThanThousand(num int) string {
	if num == 0 {
		return ""
	} else if num < 20 {
		return ones[num]
	} else if num < 100 {
		remainder := num % 10
		if remainder == 0 {
			return tens[num/10]
		}
		return tens[num/10] + " " + ones[remainder]
	} else {
		remainder := num % 100
		if remainder == 0 {
			return ones[num/100] + " hundred"
		}
		return ones[num/100] + " hundred " + convertLessThanThousand(remainder)
	}
}

func numberToWords(num int) string {
	if num == 0 {
		return "zero"
	}

	result := ""

	// For Indian numbering system (crores)
	if num >= 10000000 {
		crores := num / 10000000
		result += convertLessThanThousand(crores) + " crore "
		num %= 10000000
	}

	// Lakhs (100 thousand)
	if num >= 100000 {
		lakhs := num / 100000
		result += convertLessThanThousand(lakhs) + " lakh "
		num %= 100000
	}

	// Thousands
	if num >= 1000 {
		thousands := num / 1000
		result += convertLessThanThousand(thousands) + " thousand "
		num %= 1000
	}

	// Hundreds and below
	if num > 0 {
		result += convertLessThanThousand(num)
	}

	return strings.TrimSpace(result)
}

func AmountInWords(amount float64) string {
	// Initialize title caser
	caser := cases.Title(language.English)

	// Handle negative amounts
	if amount < 0 {
		return "minus " + AmountInWords(-amount)
	}

	// Split amount into rupees and paise
	rupees := int(amount)
	paise := int(math.Round((amount - float64(rupees)) * 100))

	var result strings.Builder

	// Convert rupees to words
	if rupees == 0 && paise == 0 {
		return "Zero rupees only"
	}

	if rupees > 0 {
		rupeesInWords := numberToWords(rupees)
		result.WriteString(caser.String(rupeesInWords))
		result.WriteString(" rupee")
		if rupees != 1 {
			result.WriteString("s")
		}
	}

	// Add paise if applicable
	if paise > 0 {
		if rupees > 0 {
			result.WriteString(" and ")
		}
		paiseInWords := numberToWords(paise)
		result.WriteString(caser.String(paiseInWords))
		result.WriteString(" paise")
	}

	result.WriteString(" only")
	return result.String()
}
