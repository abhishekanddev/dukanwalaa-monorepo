# Customer API Documentation

## Base URL
```
http://localhost:4040/api/v1
```

## Authentication
All protected endpoints require a Bearer token in the Authorization header:
```
Authorization: Bearer <your_jwt_token>
```

## Product Endpoints

### 1. Get Product List (Protected)
Get a paginated, filtered, and sorted list of products for a vendor.

**Endpoint:** `GET /product/list`

**Query Parameters:**
```javascript
{
  page: number,      // Default: 1
  limit: number,     // Default: 10, Max: 100
  sortBy: string,    // Options: "createdAt", "name", "price", "stock", "updatedAt"
  order: string,     // Options: "asc", "desc"
  search: string,    // Search in name, description, and SKU
  category: string,  // Filter by category ID
  minPrice: number,  // Minimum price filter
  maxPrice: number,  // Maximum price filter
  isActive: boolean  // Filter by active status
}
```

**Example Request:**
```
GET /product/list?page=1&limit=10&sortBy=price&order=desc&search=shirt&category=123&minPrice=10&maxPrice=100&isActive=true
```

**Success Response (200):**
```javascript
{
  "status": true,
  "message": "Products fetched successfully",
  "data": {
    "products": [
      {
        "id": "string",
        "vendorId": "string",
        "sku": "string",
        "name": "string",
        "description": "string",
        "keyFeature": "string",
        "brand": "string",
        "categoryIds": ["string"],
        "categoryNames": ["string"],
        "price": "string",
        "discountPrice": "string",
        "stock": number,
        "images": ["string"],
        "mainImageUrl": "string",
        "unit": "string",
        "ingredients": "string",
        "shelfLife": "string",
        "taxRate": number,
        "returnPolicy": "string",
        "rating": number,
        "isActive": boolean,
        "createdAt": number,
        "updatedAt": number
      }
    ],
    "metadata": {
      "currentPage": number,
      "totalPages": number,
      "totalItems": number,
      "itemsPerPage": number,
      "hasNextPage": boolean,
      "hasPrevPage": boolean
    },
    "filters": {
      "search": "string",
      "category": "string",
      "minPrice": number,
      "maxPrice": number,
      "isActive": boolean
    },
    "sorting": {
      "field": "string",
      "order": "string"
    }
  }
}
```

### 2. Get Product by ID (Protected)
Get a single product by its ID.

**Endpoint:** `GET /product/:productId`

**Success Response (200):**
```javascript
{
  "status": true,
  "message": "Product fetched successfully",
  "data": {
    "id": "string",
    "vendorId": "string",
    "sku": "string",
    "name": "string",
    // ... (same as product object above)
  }
}
```

### 3. Create Product (Protected)
Create a new product.

**Endpoint:** `POST /product`

**Request Body:**
```javascript
{
  "name": "string",          // Required
  "description": "string",   // Required
  "price": "string",        // Required
  "categoryIds": ["string"], // Required
  "stock": number,          // Required
  "images": ["string"],     // Required
  "brand": "string",
  "keyFeature": "string",
  "discountPrice": "string",
  "unit": "string",
  "ingredients": "string",
  "shelfLife": "string",
  "taxRate": number,
  "returnPolicy": "string",
  "isActive": boolean
}
```

**Success Response (201):**
```javascript
{
  "status": true,
  "message": "Product created successfully",
  "data": {
    // Created product object
  }
}
```

### 4. Update Product (Protected)
Update an existing product.

**Endpoint:** `PUT /product/update/:productId`

**Request Body:** Same as Create Product

**Success Response (200):**
```javascript
{
  "status": true,
  "message": "Product updated successfully",
  "data": {
    // Updated product object
  }
}
```

### 5. Delete Product (Protected)
Delete a product.

**Endpoint:** `DELETE /product/:productId`

**Success Response (204):**
```javascript
{
  "status": true,
  "message": "Product deleted successfully"
}
```

### 6. Bulk Create Products (Protected)
Create multiple products at once.

**Endpoint:** `POST /product/addBulkProducts`

**Request Body:**
```javascript
[
  {
    // Product object (same as Create Product)
  },
  // ... more products
]
```

**Success Response (201):**
```javascript
{
  "status": true,
  "message": "Products created successfully",
  "data": [
    // Array of created product objects
  ]
}
```

### 7. Bulk Delete Products (Protected)
Delete multiple products at once.

**Endpoint:** `POST /product/bulkDeleteProduct`

**Request Body:**
```javascript
["productId1", "productId2", ...]
```

**Success Response (200):**
```javascript
{
  "status": true,
  "message": "X products deleted successfully"
}
```

### 8. Search Products (Protected)
Search products by name for a specific vendor.

**Endpoint:** `GET /product/search/:vendorId`

**Query Parameters:**
```javascript
{
  name: string  // Required: Search term
}
```

**Success Response (200):**
```javascript
{
  "status": true,
  "message": "Products fetched successfully",
  "data": [
    // Array of matching product objects
  ]
}
```

## Error Responses

All endpoints may return the following error responses:

### 400 Bad Request
```javascript
{
  "status": false,
  "message": "Error description",
  "data": null
}
```

### 401 Unauthorized
```javascript
{
  "status": false,
  "message": "Unauthorized access",
  "data": null
}
```

### 404 Not Found
```javascript
{
  "status": false,
  "message": "Product not found",
  "data": null
}
```

### 500 Internal Server Error
```javascript
{
  "status": false,
  "message": "Internal server error",
  "data": null
}
```

## Rate Limiting
- Read operations: 50 requests per second
- Write operations: 10 requests per second
- Bulk operations: 2 requests per second

## Notes
1. All timestamps (createdAt, updatedAt) are in Unix milliseconds
2. Images should be provided as URLs
3. Price and discountPrice should be strings in decimal format (e.g., "99.99")
4. The API uses pagination to limit response size
5. Search is case-insensitive and matches partial strings
