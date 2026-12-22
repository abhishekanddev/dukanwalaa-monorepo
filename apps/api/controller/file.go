package controller

import (
	"fmt"
	"time"

	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
)

// UploadFile handles file upload requests
func UploadFile(c *fiber.Ctx) error {
	// Get file from form
	folderName := c.Params("folderName")
	file, err := c.FormFile("file")
	if err != nil {
		logger.LogError("Error getting file from form: %v", err)
		return c.Status(fiber.StatusBadRequest).JSON(models.FileUploadResponse{
			Status:  false,
			Message: "No file uploaded",
		})
	}

	// Validate file size
	if !utils.ValidateFileSize(file.Size) {
		return c.Status(fiber.StatusBadRequest).JSON(models.FileUploadResponse{
			Status:  false,
			Message: "File size exceeds maximum limit of 10MB",
		})
	}

	// Validate file type
	contentType := file.Header.Get("Content-Type")
	if !utils.ValidateFileType(contentType) {
		return c.Status(fiber.StatusBadRequest).JSON(models.FileUploadResponse{
			Status:  false,
			Message: "Invalid file type",
		})
	}

	// Upload file to S3
	
	fileURL, err := utils.UploadFileToS3(file, folderName)
	if err != nil {
		logger.LogError("Error uploading file to S3: %v", err)
		return c.Status(fiber.StatusInternalServerError).JSON(models.FileUploadResponse{
			Status:  false,
			Message: fmt.Sprintf("Failed to upload file: %v", err),
		})
	}

	// Create response
	fileUpload := &models.FileUpload{
		FileName:    file.Filename,
		FileURL:     fileURL,
		FileSize:    file.Size,
		ContentType: contentType,
		UploadedAt:  time.Now().UnixMilli(),
	}

	return c.Status(fiber.StatusOK).JSON(models.FileUploadResponse{
		Status:  true,
		Message: "File uploaded successfully",
		Data:    fileUpload,
	})
}
