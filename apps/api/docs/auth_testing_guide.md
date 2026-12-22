# Authentication Testing Guide

## Postman Test Collection

### 1. Environment Setup
Create a new environment with these variables:
```json
{
    "baseUrl": "http://localhost:4040/api/v1",
    "mobile": "your-test-mobile",
    "orderId": "",
    "otp": "",
    "token": ""
}
```

### 2. Test Cases

#### A. Send OTP Flow
```javascript
// Test Case: Send OTP Success
pm.test("Send OTP Success", function () {
    const response = pm.response.json();
    pm.expect(response.status).to.be.true;
    pm.expect(response.data.orderId).to.exist;
    pm.environment.set('orderId', response.data.orderId);
});

// Test Case: Invalid Mobile Format
pm.test("Invalid Mobile Format", function () {
    const response = pm.response.json();
    pm.expect(response.status).to.be.false;
    pm.expect(response.message).to.include("invalid mobile");
});

// Test Case: Rate Limit Check
pm.test("Rate Limit Headers", function () {
    pm.expect(pm.response.headers.get('X-RateLimit-Remaining')).to.exist;
});
```

#### B. Verify OTP Flow
```javascript
// Test Case: Verify OTP Success
pm.test("Verify OTP Success", function () {
    const response = pm.response.json();
    pm.expect(response.status).to.be.true;
    pm.expect(response.data.token).to.exist;
    pm.environment.set('token', response.data.token);
});

// Test Case: Invalid OTP
pm.test("Invalid OTP", function () {
    const response = pm.response.json();
    pm.expect(response.status).to.be.false;
    pm.expect(response.message).to.include("invalid OTP");
});

// Test Case: Expired OrderId
pm.test("Expired OrderId", function () {
    const response = pm.response.json();
    pm.expect(response.status).to.be.false;
    pm.expect(response.message).to.include("expired");
});
```

### 3. Automated Test Flow

```javascript
// Complete Auth Flow Test
const authFlow = {
    name: "Complete Authentication Flow",
    tests: [
        {
            name: "1. Send OTP",
            request: {
                method: 'POST',
                url: '{{baseUrl}}/auth/send-otp',
                body: {
                    mobile: '{{mobile}}'
                }
            },
            test: function() {
                const response = pm.response.json();
                pm.expect(response.status).to.be.true;
                pm.expect(response.data.orderId).to.exist;
                pm.environment.set('orderId', response.data.orderId);
            }
        },
        {
            name: "2. Verify OTP",
            request: {
                method: 'POST',
                url: '{{baseUrl}}/auth/verify-otp',
                body: {
                    mobile: '{{mobile}}',
                    orderId: '{{orderId}}',
                    otp: '{{otp}}'
                }
            },
            test: function() {
                const response = pm.response.json();
                pm.expect(response.status).to.be.true;
                pm.expect(response.data.token).to.exist;
                pm.environment.set('token', response.data.token);
            }
        }
    ]
};
```

## Jest Unit Tests

### 1. API Client Tests
```typescript
// auth.test.ts
import { sendOTP, verifyOTP } from '../api/auth';

describe('Auth API', () => {
    it('should send OTP successfully', async () => {
        const mobile = '1234567890';
        const orderId = await sendOTP(mobile);
        expect(orderId).toBeTruthy();
        expect(typeof orderId).toBe('string');
    });

    it('should verify OTP successfully', async () => {
        const mobile = '1234567890';
        const orderId = 'test-order-id';
        const otp = '123456';
        const token = await verifyOTP(mobile, orderId, otp);
        expect(token).toBeTruthy();
        expect(typeof token).toBe('string');
    });

    it('should handle invalid mobile format', async () => {
        const mobile = 'invalid';
        await expect(sendOTP(mobile)).rejects.toThrow();
    });

    it('should handle invalid OTP', async () => {
        const mobile = '1234567890';
        const orderId = 'test-order-id';
        const otp = 'invalid';
        await expect(verifyOTP(mobile, orderId, otp)).rejects.toThrow();
    });
});
```

### 2. React Component Tests
```typescript
// AuthComponent.test.tsx
import { render, fireEvent, waitFor } from '@testing-library/react';
import AuthComponent from '../components/AuthComponent';

describe('AuthComponent', () => {
    it('should render send OTP form', () => {
        const { getByPlaceholderText, getByText } = render(<AuthComponent />);
        expect(getByPlaceholderText('Enter mobile number')).toBeInTheDocument();
        expect(getByText('Send OTP')).toBeInTheDocument();
    });

    it('should handle send OTP success', async () => {
        const { getByPlaceholderText, getByText } = render(<AuthComponent />);
        const input = getByPlaceholderText('Enter mobile number');
        const button = getByText('Send OTP');

        fireEvent.change(input, { target: { value: '1234567890' } });
        fireEvent.click(button);

        await waitFor(() => {
            expect(getByPlaceholderText('Enter OTP')).toBeInTheDocument();
        });
    });

    it('should handle verification success', async () => {
        const { getByPlaceholderText, getByText } = render(<AuthComponent />);
        
        // Send OTP
        fireEvent.change(getByPlaceholderText('Enter mobile number'), {
            target: { value: '1234567890' }
        });
        fireEvent.click(getByText('Send OTP'));

        // Verify OTP
        await waitFor(() => {
            const otpInput = getByPlaceholderText('Enter OTP');
            fireEvent.change(otpInput, { target: { value: '123456' } });
            fireEvent.click(getByText('Verify OTP'));
        });

        await waitFor(() => {
            expect(getByText('Authentication successful!')).toBeInTheDocument();
        });
    });
});
```

## Integration Tests

### 1. API Integration Tests
```typescript
// auth.integration.test.ts
import request from 'supertest';
import app from '../app';

describe('Auth API Integration', () => {
    it('should complete auth flow', async () => {
        // Send OTP
        const sendResponse = await request(app)
            .post('/api/v1/auth/send-otp')
            .send({ mobile: '1234567890' });

        expect(sendResponse.status).toBe(200);
        expect(sendResponse.body.data.orderId).toBeTruthy();

        const orderId = sendResponse.body.data.orderId;

        // Verify OTP
        const verifyResponse = await request(app)
            .post('/api/v1/auth/verify-otp')
            .send({
                mobile: '1234567890',
                orderId,
                otp: '123456'
            });

        expect(verifyResponse.status).toBe(200);
        expect(verifyResponse.body.data.token).toBeTruthy();
    });
});
```

### 2. E2E Tests (Cypress)
```typescript
// auth.spec.ts
describe('Authentication Flow', () => {
    it('should complete auth flow', () => {
        cy.visit('/login');

        // Send OTP
        cy.get('input[placeholder="Enter mobile number"]')
            .type('1234567890');
        cy.get('button').contains('Send OTP').click();

        // Verify OTP
        cy.get('input[placeholder="Enter OTP"]')
            .should('exist')
            .type('123456');
        cy.get('button').contains('Verify OTP').click();

        // Check success
        cy.contains('Authentication successful!')
            .should('be.visible');
        
        // Verify token storage
        cy.window().its('localStorage.token')
            .should('exist');
    });
});
```

## Performance Testing

### 1. Load Testing (k6)
```javascript
// auth.k6.js
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
    vus: 10,
    duration: '30s',
};

export default function () {
    // Send OTP
    const sendResponse = http.post(
        'http://localhost:4040/api/v1/auth/send-otp',
        JSON.stringify({ mobile: '1234567890' }),
        { headers: { 'Content-Type': 'application/json' } }
    );

    check(sendResponse, {
        'send otp status is 200': (r) => r.status === 200,
        'has orderId': (r) => JSON.parse(r.body).data.orderId !== undefined,
    });

    sleep(1);

    // Verify OTP
    const orderId = JSON.parse(sendResponse.body).data.orderId;
    const verifyResponse = http.post(
        'http://localhost:4040/api/v1/auth/verify-otp',
        JSON.stringify({
            mobile: '1234567890',
            orderId,
            otp: '123456'
        }),
        { headers: { 'Content-Type': 'application/json' } }
    );

    check(verifyResponse, {
        'verify otp status is 200': (r) => r.status === 200,
        'has token': (r) => JSON.parse(r.body).data.token !== undefined,
    });

    sleep(1);
}
```

## Security Testing

### 1. Rate Limiting Test
```typescript
describe('Rate Limiting', () => {
    it('should handle rate limits', async () => {
        const requests = Array(100).fill(null).map(() => 
            request(app)
                .post('/api/v1/auth/send-otp')
                .send({ mobile: '1234567890' })
        );

        const responses = await Promise.all(requests);
        const rateLimited = responses.some(r => r.status === 429);
        expect(rateLimited).toBe(true);
    });
});
```

### 2. Token Security Test
```typescript
describe('Token Security', () => {
    it('should reject expired tokens', async () => {
        const expiredToken = 'expired.jwt.token';
        const response = await request(app)
            .get('/api/v1/protected-route')
            .set('Authorization', `Bearer ${expiredToken}`);

        expect(response.status).toBe(401);
    });
});
