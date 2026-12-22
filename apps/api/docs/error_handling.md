# Error Handling Guide

## Common Error Codes and Solutions

### Authentication Errors (401)

#### Token Missing
```json
{
    "status": false,
    "message": "Token can not be empty",
    "data": null
}
```
**Solution**: Include JWT token in Authorization header
```
Authorization: Bearer your-token-here
```

#### Token Expired
```json
{
    "status": false,
    "message": "Token is expired",
    "data": null
}
```
**Solution**: Request a new token through authentication endpoint

#### Invalid Token
```json
{
    "status": false,
    "message": "Token is invalid",
    "data": null
}
```
**Solution**: Ensure token is properly formatted and valid

### Validation Errors (400)

#### Invalid Input Format
```json
{
    "status": false,
    "message": "Invalid input format",
    "data": null
}
```
**Solution**: Check request body format matches API specification

#### Invalid Page Number
```json
{
    "status": false,
    "message": "Page number must be greater than 0",
    "data": null
}
```
**Solution**: Use page numbers starting from 1

#### Invalid Limit Value
```json
{
    "status": false,
    "message": "Limit must be between 1 and 100",
    "data": null
}
```
**Solution**: Use limit values between 1 and 100

#### Invalid Product ID Format
```json
{
    "status": false,
    "message": "Invalid product ID format",
    "data": null
}
```
**Solution**: Ensure product ID is a valid MongoDB ObjectID

### Not Found Errors (404)

#### Product Not Found
```json
{
    "status": false,
    "message": "Product not found",
    "data": null
}
```
**Solution**: Verify product ID exists

#### No Products Found
```json
{
    "status": false,
    "message": "No products found",
    "data": null
}
```
**Solution**: Adjust search/filter criteria

### Permission Errors (403)

#### Unauthorized Access
```json
{
    "status": false,
    "message": "Product not found or you don't have permission to update it",
    "data": null
}
```
**Solution**: Verify you have proper permissions and correct vendorId

### Rate Limit Errors (429)

#### Too Many Requests
```json
{
    "status": false,
    "message": "Too many requests, please try again later",
    "data": null
}
```
**Solution**: 
- Respect rate limits:
  - Read operations: 50/second
  - Write operations: 10/second
  - Bulk operations: 2/second
- Check Retry-After header for wait time

### Server Errors (500)

#### Database Error
```json
{
    "status": false,
    "message": "Error fetching products",
    "data": null
}
```
**Solution**: Contact API support if persistent

#### Processing Error
```json
{
    "status": false,
    "message": "Error processing products data",
    "data": null
}
```
**Solution**: Verify request data format and try again

## Best Practices for Error Handling

1. **Always Check Status**
```javascript
if (!response.status) {
    // Handle error based on message
    console.error(response.message);
    return;
}
```

2. **Implement Retry Logic**
```javascript
async function fetchWithRetry(url, options, maxRetries = 3) {
    for (let i = 0; i < maxRetries; i++) {
        try {
            const response = await fetch(url, options);
            if (response.status === 429) {
                const retryAfter = response.headers.get('Retry-After');
                await new Promise(resolve => 
                    setTimeout(resolve, (retryAfter || 1) * 1000)
                );
                continue;
            }
            return response;
        } catch (error) {
            if (i === maxRetries - 1) throw error;
        }
    }
}
```

3. **Handle Token Expiration**
```javascript
async function handleResponse(response) {
    if (response.status === 401 && 
        response.message === "Token is expired") {
        // Refresh token and retry request
        await refreshToken();
        return retryRequest();
    }
    return response;
}
```

4. **Validate Input Before Sending**
```javascript
function validateProduct(product) {
    if (!product.name || !product.price || !product.categoryIds) {
        throw new Error("Missing required fields");
    }
    if (product.price <= 0) {
        throw new Error("Price must be greater than 0");
    }
    // Add more validations as needed
}
```

5. **Log Errors for Debugging**
```javascript
function handleError(error, context) {
    console.error(`Error in ${context}:`, {
        message: error.message,
        status: error.status,
        timestamp: new Date().toISOString(),
        // Add relevant context
    });
}
```

## Common Error Prevention

1. Always validate input data before sending requests
2. Implement proper token management
3. Handle rate limiting with exponential backoff
4. Use proper error boundaries in UI components
5. Implement proper loading and error states
6. Cache successful responses when appropriate
7. Use proper type checking and validation
8. Handle network errors gracefully
