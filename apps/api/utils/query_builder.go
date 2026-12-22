package utils

import (
	"math"

	"github.com/dukannwalaa/customer-api/models"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo/options"
)

// BuildProductQuery builds MongoDB query and options from pagination parameters
func BuildProductQuery(vendorId string, query models.PaginationQuery) (bson.M, *options.FindOptions, *models.Metadata, error) {
	// Build filter
	filter := bson.M{"vendorId": vendorId}

	// Add isActive filter if provided
	if query.IsActive != nil {
		filter["isActive"] = *query.IsActive
	}

	// Add search filter if provided
	if query.Search != "" {
		filter["$or"] = []bson.M{
			{"name": bson.M{"$regex": query.Search, "$options": "i"}},
			{"description": bson.M{"$regex": query.Search, "$options": "i"}},
			{"sku": bson.M{"$regex": query.Search, "$options": "i"}},
		}
	}

	// Add category filter if provided
	if query.Category != "" {
		filter["categoryIds"] = query.Category
	}

	// Add price range filter if provided
	if query.MinPrice > 0 || query.MaxPrice > 0 {
		priceFilter := bson.M{}
		if query.MinPrice > 0 {
			priceFilter["$gte"] = query.MinPrice
		}
		if query.MaxPrice > 0 {
			priceFilter["$lte"] = query.MaxPrice
		}
		if len(priceFilter) > 0 {
			filter["price"] = priceFilter
		}
	}

	// Set default values for pagination
	if query.Page < 1 {
		query.Page = 1
	}
	if query.Limit < 1 || query.Limit > 100 {
		query.Limit = 10
	}

	// Validate sort field
	if query.SortBy == "" {
		query.SortBy = "createdAt"
	}
	validSortFields := map[string]bool{
		"createdAt": true,
		"name":      true,
		"price":     true,
		"stock":     true,
		"updatedAt": true,
	}
	if !validSortFields[query.SortBy] {
		query.SortBy = "createdAt"
	}

	// Set sort order
	sortValue := 1
	if query.Order == "desc" {
		sortValue = -1
	}

	// Calculate skip value
	skip := (query.Page - 1) * query.Limit

	// Create find options
	findOptions := options.Find().
		SetSort(bson.D{{Key: query.SortBy, Value: sortValue}}).
		SetSkip(int64(skip)).
		SetLimit(int64(query.Limit))

	return filter, findOptions, nil, nil
}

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
