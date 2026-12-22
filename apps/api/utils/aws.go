package utils

import (
	"context"
	"fmt"
	"mime/multipart"
	"os"
	"time"

	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/credentials"
	"github.com/aws/aws-sdk-go-v2/service/s3"
	s3types "github.com/aws/aws-sdk-go-v2/service/s3/types"
	"github.com/dukannwalaa/customer-api/logger"
)

var (
	s3Client *s3.Client
)

// InitAWS initializes the AWS S3 client
func InitAWS(accessKey, secretKey, region string) error {
	cfg, err := config.LoadDefaultConfig(context.TODO(),
		config.WithRegion(region),
		config.WithCredentialsProvider(credentials.NewStaticCredentialsProvider(
			accessKey,
			secretKey,
			"",
		)),
	)
	if err != nil {
		return fmt.Errorf("unable to load AWS SDK config: %v", err)
	}

	s3Client = s3.NewFromConfig(cfg)
	return nil
}

// UploadFileToS3 uploads a file to AWS S3 and returns the file URL
func UploadFileToS3(file *multipart.FileHeader, folderName string) (string, error) {
	// Open the uploaded file
	src, err := file.Open()
	if err != nil {
		return "", fmt.Errorf("failed to open file: %v", err)
	}
	defer src.Close()

	// Generate unique filename using timestamp
	timestamp := time.Now().UnixMilli()
	key := fmt.Sprintf("%s/%d_%s", folderName, timestamp, file.Filename)

	// Upload to S3 with public-read ACL
	bucketName := os.Getenv("AWS_BUCKET_NAME")
	_, err = s3Client.PutObject(context.TODO(), &s3.PutObjectInput{
		Bucket:      aws.String(bucketName),
		Key:         aws.String(key),
		Body:        src,
		ContentType: aws.String(file.Header.Get("Content-Type")),
		ACL:         s3types.ObjectCannedACLPublicRead, // Set ACL to public-read
	})
	if err != nil {
		logger.LogError("Failed to upload file to S3: %v", err)
		return "", fmt.Errorf("failed to upload file to S3: %v", err)
	}

	// Generate file URL
	fileURL := fmt.Sprintf("https://%s.s3.amazonaws.com/%s", bucketName, key)
	return fileURL, nil
}

// ValidateFileType checks if the file type is allowed
func ValidateFileType(contentType string) bool {
	allowedTypes := map[string]bool{
		"image/jpeg":      true,
		"image/jpg":       true,
		"image/png":       true,
		"image/gif":       true,
		"application/pdf": true,
		"image/webp":      true,
		// Add more allowed types as needed
	}
	return allowedTypes[contentType]
}

// ValidateFileSize checks if the file size is within limits (10MB)
func ValidateFileSize(size int64) bool {
	maxSize := int64(10 * 1024 * 1024) // 10MB in bytes
	return size <= maxSize
}
