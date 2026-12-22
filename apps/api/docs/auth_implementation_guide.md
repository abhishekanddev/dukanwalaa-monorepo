# Authentication Implementation Guide

## Overview
This guide demonstrates how to implement the OTP-based authentication flow across different platforms and frameworks.

## Authentication Flow
1. Send OTP → Get orderId
2. Enter OTP + orderId → Get token
3. Use token for subsequent requests

## 1. Postman Implementation

### Send OTP Request
```javascript
// Pre-request Script
// None needed

// Request
POST {{baseUrl}}/auth/send-otp
Content-Type: application/json

{
    "mobile": "{{mobile}}"
}

// Test Script
const response = pm.response.json();
if (response.status && response.data && response.data.orderId) {
    pm.environment.set('orderId', response.data.orderId);
    console.log('OrderId saved:', response.data.orderId);
}
```

### Verify OTP Request
```javascript
// Pre-request Script
const orderId = pm.environment.get('orderId');
if (!orderId) {
    console.error('OrderId not found. Run Send OTP first.');
}

// Request
POST {{baseUrl}}/auth/verify-otp
Content-Type: application/json

{
    "mobile": "{{mobile}}",
    "orderId": "{{orderId}}",
    "otp": "{{otp}}"
}

// Test Script
const response = pm.response.json();
if (response.status && response.data && response.data.token) {
    pm.environment.set('token', response.data.token);
    pm.environment.unset('orderId'); // Clean up
}
```

## 2. React/TypeScript Implementation

### API Client Setup
```typescript
// api/auth.ts
interface AuthResponse {
    status: boolean;
    message: string;
    data: {
        orderId?: string;
        token?: string;
    };
}

export const sendOTP = async (mobile: string): Promise<string> => {
    const response = await fetch('/api/v1/auth/send-otp', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ mobile })
    });
    
    const result: AuthResponse = await response.json();
    if (!result.status || !result.data.orderId) {
        throw new Error(result.message || 'Failed to send OTP');
    }
    
    return result.data.orderId;
};

export const verifyOTP = async (
    mobile: string,
    orderId: string,
    otp: string
): Promise<string> => {
    const response = await fetch('/api/v1/auth/verify-otp', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ mobile, orderId, otp })
    });
    
    const result: AuthResponse = await response.json();
    if (!result.status || !result.data.token) {
        throw new Error(result.message || 'Failed to verify OTP');
    }
    
    return result.data.token;
};
```

### React Hook
```typescript
// hooks/useAuth.ts
import { useState } from 'react';
import { sendOTP, verifyOTP } from '../api/auth';

interface AuthState {
    mobile: string;
    orderId: string;
    token: string;
    loading: boolean;
    error: string | null;
}

export const useAuth = () => {
    const [state, setState] = useState<AuthState>({
        mobile: '',
        orderId: '',
        token: '',
        loading: false,
        error: null
    });

    const handleSendOTP = async () => {
        try {
            setState(prev => ({ ...prev, loading: true, error: null }));
            const orderId = await sendOTP(state.mobile);
            setState(prev => ({ ...prev, orderId, loading: false }));
        } catch (error) {
            setState(prev => ({
                ...prev,
                loading: false,
                error: error instanceof Error ? error.message : 'Failed to send OTP'
            }));
        }
    };

    const handleVerifyOTP = async (otp: string) => {
        try {
            setState(prev => ({ ...prev, loading: true, error: null }));
            const token = await verifyOTP(state.mobile, state.orderId, otp);
            setState(prev => ({ 
                ...prev, 
                token,
                orderId: '', // Clear orderId
                loading: false 
            }));
            localStorage.setItem('token', token);
        } catch (error) {
            setState(prev => ({
                ...prev,
                loading: false,
                error: error instanceof Error ? error.message : 'Failed to verify OTP'
            }));
        }
    };

    return {
        ...state,
        setMobile: (mobile: string) => setState(prev => ({ ...prev, mobile })),
        sendOTP: handleSendOTP,
        verifyOTP: handleVerifyOTP
    };
};
```

## 3. Axios Implementation

```typescript
// api/axios-client.ts
import axios from 'axios';

const api = axios.create({
    baseURL: process.env.REACT_APP_API_URL,
    headers: {
        'Content-Type': 'application/json'
    }
});

export const auth = {
    sendOTP: async (mobile: string) => {
        const { data } = await api.post('/auth/send-otp', { mobile });
        return data.data.orderId;
    },
    
    verifyOTP: async (mobile: string, orderId: string, otp: string) => {
        const { data } = await api.post('/auth/verify-otp', {
            mobile,
            orderId,
            otp
        });
        return data.data.token;
    }
};

// Add token to all subsequent requests
api.interceptors.request.use(config => {
    const token = localStorage.getItem('token');
    if (token) {
        config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
});

// Handle token expiration
api.interceptors.response.use(
    response => response,
    error => {
        if (error.response?.status === 401) {
            localStorage.removeItem('token');
            window.location.href = '/login';
        }
        return Promise.reject(error);
    }
);
```

## 4. Error Handling

### Common Errors

1. **Missing orderId**
```typescript
if (!orderId) {
    throw new Error('Please send OTP first');
}
```

2. **Invalid OTP**
```typescript
if (error.response?.status === 400) {
    throw new Error('Invalid OTP. Please try again.');
}
```

3. **Expired orderId**
```typescript
if (error.response?.status === 404) {
    throw new Error('OTP expired. Please request a new one.');
}
```

### Best Practices

1. **Token Storage**
```typescript
// Store token
localStorage.setItem('token', token);

// Use token
const token = localStorage.getItem('token');

// Clear token
localStorage.removeItem('token');
```

2. **Request Retry**
```typescript
const retryRequest = async (fn: () => Promise<any>, maxRetries = 3) => {
    for (let i = 0; i < maxRetries; i++) {
        try {
            return await fn();
        } catch (error) {
            if (i === maxRetries - 1) throw error;
            await new Promise(resolve => setTimeout(resolve, 1000 * (i + 1)));
        }
    }
};
```

3. **Validation**
```typescript
const validateMobile = (mobile: string): boolean => {
    return /^\d{10}$/.test(mobile);
};

const validateOTP = (otp: string): boolean => {
    return /^\d{6}$/.test(otp);
};
```

## 5. Security Considerations

1. **Token Security**
- Use secure storage
- Clear on logout
- Handle expiration
- Implement refresh flow

2. **Input Validation**
- Validate mobile format
- Validate OTP format
- Sanitize inputs
- Handle edge cases

3. **Error Messages**
- Don't expose internals
- Use user-friendly messages
- Log detailed errors
- Handle all cases

4. **Rate Limiting**
- Handle 429 responses
- Implement backoff
- Show user feedback
- Prevent brute force
