# API Documentation Guide

## Overview
This directory contains comprehensive documentation for the Customer API, including API specifications and testing tools.

## Files

### 1. API Documentation (`api_documentation.md`)
Complete API documentation including:
- Endpoint descriptions
- Request/response formats
- Authentication details
- Query parameters
- Error handling
- Rate limiting information

### 2. Postman Collection (`Customer_API.postman_collection.json`)
Ready-to-use Postman collection for testing the API.

## Getting Started

### Using the API Documentation
1. Start with `api_documentation.md` for a complete overview of available endpoints
2. Each endpoint includes:
   - URL structure
   - Required headers
   - Request/response formats
   - Example requests
   - Possible response codes

### Using the Postman Collection
1. Install [Postman](https://www.postman.com/downloads/)
2. Import the collection:
   - Open Postman
   - Click "Import"
   - Select `Customer_API.postman_collection.json`
3. Set up environment variables:
   - Create a new environment in Postman
   - Set the following variables:
     ```
     baseUrl: http://localhost:4040/api/v1
     token: your-jwt-token-here
     ```

## Authentication
- All protected endpoints require a JWT token
- Add token in Authorization header:
  ```
  Authorization: Bearer <your_jwt_token>
  ```

## Common Query Parameters
For endpoints that support pagination:
```
page: Page number (default: 1)
limit: Items per page (default: 10, max: 100)
sortBy: Field to sort by
order: Sort order (asc/desc)
```

## Testing Examples

### 1. Get Product List
```bash
# Basic request
GET {{baseUrl}}/product/list

# With filters
GET {{baseUrl}}/product/list?page=1&limit=10&sortBy=price&order=desc&search=shirt
```

### 2. Create Product
```bash
POST {{baseUrl}}/product
Content-Type: application/json

{
    "name": "Test Product",
    "description": "Product description",
    "price": "99.99",
    "categoryIds": ["category-id"],
    "stock": 100,
    "images": ["https://example.com/image.jpg"]
}
```

## Error Handling
All endpoints return standardized error responses:
```javascript
{
    "status": false,
    "message": "Error description",
    "data": null
}
```

## Rate Limiting
- Read operations: 50 requests/second
- Write operations: 10 requests/second
- Bulk operations: 2 requests/second

## Best Practices
1. Always check response status codes
2. Handle pagination for large data sets
3. Include proper error handling
4. Use appropriate content types
5. Validate request data before sending

## Need Help?
- Check the API documentation first
- Use the Postman collection for testing
- Ensure proper authentication
- Verify request formats
- Check error responses for troubleshooting

## Updates
The documentation is maintained alongside the API code. Check for updates when new API versions are released.
