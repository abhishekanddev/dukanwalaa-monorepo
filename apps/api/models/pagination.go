package models

// PaginationQuery represents query parameters for pagination, filtering, and sorting
type PaginationQuery struct {
	Page     int     `json:"page" query:"page"`
	Limit    int     `json:"limit" query:"limit"`
	SortBy   string  `json:"sortBy" query:"sortBy"`
	Order    string  `json:"order" query:"order"`
	Search   string  `json:"search" query:"search"`
	Category string  `json:"category" query:"category"`
	MinPrice float64 `json:"minPrice" query:"minPrice"`
	MaxPrice float64 `json:"maxPrice" query:"maxPrice"`
	IsActive *bool   `json:"isActive" query:"isActive"`
}

// PaginationResponse represents the paginated response structure
type PaginationResponse struct {
	Data     interface{} `json:"data"`
	Metadata Metadata    `json:"metadata"`
	Filters  Filters     `json:"filters"`
	Sorting  Sorting     `json:"sorting"`
}

// Metadata represents pagination metadata
type Metadata struct {
	CurrentPage  int   `json:"currentPage"`
	TotalPages   int   `json:"totalPages"`
	TotalItems   int64 `json:"totalItems"`
	ItemsPerPage int   `json:"itemsPerPage"`
	HasNextPage  bool  `json:"hasNextPage"`
	HasPrevPage  bool  `json:"hasPrevPage"`
}

// Filters represents the applied filters
type Filters struct {
	Search   string  `json:"search,omitempty"`
	Category string  `json:"category,omitempty"`
	MinPrice float64 `json:"minPrice,omitempty"`
	MaxPrice float64 `json:"maxPrice,omitempty"`
	IsActive *bool   `json:"isActive,omitempty"`
}

// Sorting represents the applied sorting
type Sorting struct {
	Field string `json:"field"`
	Order string `json:"order"`
}
