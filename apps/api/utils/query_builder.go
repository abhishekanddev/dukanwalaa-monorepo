package utils

import (
	"math"

	"github.com/dukannwalaa/customer-api/models"
)

// BuildPaginationMetadata builds pagination metadata
func BuildPaginationMetadata(totalCount int64, query models.PaginationQuery) models.Metadata {
	totalPages := int(math.Ceil(float64(totalCount) / float64(query.Limit)))

	return models.Metadata{
		CurrentPage:  query.Page,
		TotalPages:   totalPages,
		TotalItems:   totalCount,
		ItemsPerPage: query.Limit,
		HasNextPage:  query.Page < totalPages,
		HasPrevPage:  query.Page > 1,
	}
}

// BuildPaginationResponse builds the complete pagination response
func BuildPaginationResponse(data interface{}, metadata models.Metadata, query models.PaginationQuery) models.PaginationResponse {
	return models.PaginationResponse{
		Data:     data,
		Metadata: metadata,
		Filters: models.Filters{
			Search:   query.Search,
			Category: query.Category,
			MinPrice: query.MinPrice,
			MaxPrice: query.MaxPrice,
			IsActive: query.IsActive,
		},
		Sorting: models.Sorting{
			Field: query.SortBy,
			Order: query.Order,
		},
	}
}
