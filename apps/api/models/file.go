package models

// FileUpload represents the file upload response structure
type FileUpload struct {
	FileName    string `json:"fileName"`
	FileURL     string `json:"fileUrl"`
	FileSize    int64  `json:"fileSize"`
	ContentType string `json:"contentType"`
	UploadedAt  int64 `json:"uploadedAt"`
}

// FileUploadResponse represents the API response for file uploads
type FileUploadResponse struct {
	Status  bool        `json:"status"`
	Message string      `json:"message"`
	Data    *FileUpload `json:"data,omitempty"`
}
