# Postman Authentication Guide

## Setting Up Environment Variables

1. Create a new environment in Postman
2. Add these variables:
```json
{
    "baseUrl": "http://localhost:4040/api/v1",
    "mobile": "your-mobile-number",
    "otp": "",
    "orderId": "",
    "token": ""
}
```

## Authentication Flow Scripts

### 1. Send OTP Request
**Path**: `POST {{baseUrl}}/auth/send-otp`

**Request Body**:
```json
{
    "mobile": "{{mobile}}"
}
```

**Test Script** (Automatically saves orderId):
```javascript
const response = pm.response.json();
if (response.status && response.data && response.data.orderId) {
    pm.environment.set('orderId', response.data.orderId);
    console.log('OrderId saved:', response.data.orderId);
} else {
    console.error('Failed to get orderId from response');
}
```

### 2. Verify OTP Request
**Path**: `POST {{baseUrl}}/auth/verify-otp`

**Pre-request Script** (Verifies orderId exists):
```javascript
const orderId = pm.environment.get('orderId');
if (!orderId) {
    console.error('OrderId not found in environment. Run Send OTP first.');
}
```

**Request Body** (Uses saved orderId):
```json
{
    "mobile": "{{mobile}}",
    "orderId": "{{orderId}}",
    "otp": "{{otp}}"
}
```

**Test Script** (Saves token and cleans up):
```javascript
const response = pm.response.json();
if (response.status && response.data && response.data.token) {
    pm.environment.set('token', response.data.token);
    console.log('Token saved successfully');
    // Clear orderId after successful verification
    pm.environment.unset('orderId');
} else {
    console.error('Failed to get token from response');
}
```

## How It Works

1. **Send OTP Flow**:
   - Make request to send OTP
   - Response contains orderId
   - Test script automatically saves orderId to environment
   - You'll see "OrderId saved: xxx" in console

2. **Verify OTP Flow**:
   - Pre-request script checks if orderId exists
   - Request automatically uses saved orderId
   - Enter OTP in environment variables
   - Test script saves token and cleans up orderId
   - You'll see "Token saved successfully" in console

## Usage Instructions

1. **Initial Setup**:
   ```
   1. Import the collection
   2. Create environment
   3. Set baseUrl and mobile
   ```

2. **Send OTP**:
   ```
   1. Select "Send OTP" request
   2. Click Send
   3. Check console for "OrderId saved" message
   ```

3. **Verify OTP**:
   ```
   1. Get OTP from your mobile
   2. Set OTP in environment variables
   3. Select "Verify OTP" request
   4. Click Send
   5. Check console for "Token saved" message
   ```

## Error Handling

### Common Errors

1. **"OrderId not found"**
   - Solution: Run Send OTP request first
   - Check if Send OTP was successful

2. **"Failed to get orderId"**
   - Solution: Check response format
   - Verify mobile number is correct

3. **"Failed to get token"**
   - Solution: Verify OTP is correct
   - Check if orderId is still valid

### Troubleshooting

1. **Invalid OTP**:
   ```
   1. Run Send OTP again
   2. Get new orderId
   3. Try with new OTP
   ```

2. **Missing Token**:
   ```
   1. Complete auth flow again
   2. Check environment variables
   3. Verify successful response
   ```

3. **Expired orderId**:
   ```
   1. Clear environment
   2. Start flow from beginning
   3. Complete within time limit
   ```

## Best Practices

1. **Environment Management**:
   - Use separate environments (dev/prod)
   - Don't share sensitive values
   - Clear variables after testing

2. **Testing Flow**:
   - Test complete flow
   - Verify each step
   - Check environment variables

3. **Security**:
   - Don't commit OTP values
   - Clear sensitive data
   - Use secure environment

## Automated Testing

You can use these scripts in Newman for automated testing:

```bash
# Run complete auth flow
newman run collection.json -e environment.json \
    --env-var "mobile=1234567890" \
    --env-var "otp=123456"
```

## Variables Reference

| Variable | Description | Auto-Managed |
|----------|-------------|--------------|
| baseUrl  | API base URL | No |
| mobile   | Mobile number | No |
| otp      | OTP code | No |
| orderId  | Order ID from Send OTP | Yes |
| token    | Auth token | Yes |
