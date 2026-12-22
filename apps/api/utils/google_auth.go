package utils

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"time"
)

// GoogleTokenInfo represents the information contained in a verified Google ID token
type GoogleTokenInfo struct {
	// Standard claims
	Iss string `json:"iss"`
	Sub string `json:"sub"`
	Azp string `json:"azp"`
	Aud string `json:"aud"`
	Iat string `json:"iat"` // Changed from int64 to string
	Exp string `json:"exp"` // Changed from int64 to string

	// User info
	Email         string `json:"email"`
	EmailVerified string `json:"email_verified"` // String to handle "true"/"false" strings
	Name          string `json:"name"`
	Picture       string `json:"picture,omitempty"`
	GivenName     string `json:"given_name,omitempty"`
	FamilyName    string `json:"family_name,omitempty"`
	Locale        string `json:"locale,omitempty"`
}

// GoogleTokenVerifier verifies Google ID tokens
type GoogleTokenVerifier struct {
	httpClient *http.Client
}

// NewGoogleTokenVerifier creates a new GoogleTokenVerifier
func NewGoogleTokenVerifier() *GoogleTokenVerifier {
	return &GoogleTokenVerifier{
		httpClient: &http.Client{
			Timeout: 10 * time.Second,
		},
	}
}

// Verify verifies a Google ID token and returns the token information
func (v *GoogleTokenVerifier) Verify(ctx context.Context, idToken string) (*GoogleTokenInfo, error) {
	// Google's tokeninfo endpoint
	url := fmt.Sprintf("https://oauth2.googleapis.com/tokeninfo?id_token=%s", idToken)

	// Create request with context
	req, err := http.NewRequestWithContext(ctx, "GET", url, nil)
	if err != nil {
		return nil, fmt.Errorf("failed to create request: %w", err)
	}

	// Send request
	resp, err := v.httpClient.Do(req)
	if err != nil {
		return nil, fmt.Errorf("failed to send request: %w", err)
	}
	defer resp.Body.Close()

	// Check response status
	if resp.StatusCode != http.StatusOK {
		body, _ := io.ReadAll(resp.Body)
		return nil, fmt.Errorf("token verification failed with status %d: %s", resp.StatusCode, string(body))
	}

	// Read the response body
	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return nil, fmt.Errorf("failed to read response body: %w", err)
	}

	// Print the raw response for debugging (can be removed in production)
	fmt.Printf("Google token info response: %s\n", string(body))

	// First parse into a map to handle dynamic types
	var tokenMap map[string]interface{}
	if err := json.Unmarshal(body, &tokenMap); err != nil {
		return nil, fmt.Errorf("failed to parse token info: %w", err)
	}

	// Create a token info struct
	tokenInfo := &GoogleTokenInfo{}

	// Extract fields with proper type handling
	tokenInfo.Iss, _ = tokenMap["iss"].(string)
	tokenInfo.Sub, _ = tokenMap["sub"].(string)
	tokenInfo.Azp, _ = tokenMap["azp"].(string)
	tokenInfo.Aud, _ = tokenMap["aud"].(string)
	tokenInfo.Email, _ = tokenMap["email"].(string)
	tokenInfo.Name, _ = tokenMap["name"].(string)
	tokenInfo.Picture, _ = tokenMap["picture"].(string)
	tokenInfo.GivenName, _ = tokenMap["given_name"].(string)
	tokenInfo.FamilyName, _ = tokenMap["family_name"].(string)
	tokenInfo.Locale, _ = tokenMap["locale"].(string)

	// Handle email_verified which could be bool or string
	if emailVerified, ok := tokenMap["email_verified"].(bool); ok {
		if emailVerified {
			tokenInfo.EmailVerified = "true"
		} else {
			tokenInfo.EmailVerified = "false"
		}
	} else if emailVerifiedStr, ok := tokenMap["email_verified"].(string); ok {
		tokenInfo.EmailVerified = emailVerifiedStr
	}

	// Verify token is not expired
	now := time.Now().Unix()

	// Handle exp which could be number or string
	var expTime int64
	if exp, ok := tokenMap["exp"].(float64); ok {
		expTime = int64(exp)
	} else if expStr, ok := tokenMap["exp"].(string); ok {
		fmt.Sscanf(expStr, "%d", &expTime)
	}

	if expTime < now {
		return nil, errors.New("token is expired")
	}

	// Verify email is present and verified
	if tokenInfo.Email == "" {
		return nil, errors.New("email not found in token")
	}

	// Check if email is verified (comparing string value)
	if tokenInfo.EmailVerified != "true" {
		return nil, errors.New("email is not verified")
	}

	return tokenInfo, nil
}
