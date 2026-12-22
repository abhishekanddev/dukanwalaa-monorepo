import axios from 'axios';
import { API_CONFIG, API_ENDPOINTS } from '../config/api.config';

// Create axios instance with default config
const apiClient = axios.create({
  ...API_CONFIG,
  timeout: 30000, // 30 seconds
});

// List of endpoints that don't require authentication
const publicEndpoints = [
  '/vendor/sendotp',  // Updated endpoint
  '/vendor/verifyotp' // Updated endpoint
];

// Add request interceptor for authentication
apiClient.interceptors.request.use(
  (config) => {
    console.group(`🌐 API Request: ${config.method?.toUpperCase()} ${config.url}`);
    
    try {
      // Log request details
      console.log('📡 Request Details:', {
        URL: config.url,
        Method: config.method?.toUpperCase(),
        Headers: config.headers,
        Data: config.data,
      });

      // Check if the endpoint requires authentication
      const isPublicEndpoint = publicEndpoints.some(endpoint => 
        config.url?.includes(endpoint)
      );

      if (!isPublicEndpoint) {
        const token = localStorage.getItem('token');
        if (token) {
          config.headers.Authorization = `Bearer ${token}`;
          console.log('🔑 Added auth token to request');
        } else {
/* console.warn('⚠️ No auth token available for protected endpoint'); */
          window.location.href = '/login';
          return Promise.reject('Authentication required');
        }
      } else {
        console.log('🔓 Public endpoint - no auth token required');
      }
    } catch (error) {
      console.error('❌ Error in request interceptor:', error);
      throw error;
    }

    console.groupEnd();
    return config;
  },
  (error) => {
    console.group('❌ Request Interceptor Error');
    console.error('Error:', {
      message: error.message,
      stack: error.stack
    });
    console.groupEnd();
    return Promise.reject(error);
  }
);

// Add response interceptor for error handling
apiClient.interceptors.response.use(
  (response) => {
    console.group(`✅ API Response: ${response.config.method?.toUpperCase()} ${response.config.url}`);
    try {
      console.log('📥 Response Details:', {
        URL: response.config.url,
        Status: response.status,
        StatusText: response.statusText,
        Data: JSON.stringify(response.data, null, 2)
      });
    } catch (error) {
      console.error('Error logging response:', error);
    }
    console.groupEnd();
    return response;
  },
  (error) => {
    console.group('❌ API Error');
    try {
      if (error.response) {
        if (error.response.status === 401) {
          console.warn('⚠️ 401 Unauthorized - Redirecting to login');
          localStorage.removeItem('token'); // Remove the token
          window.location.href = '/login';
        }
        console.error('Response Error:', {
          Status: error.response.status,
          StatusText: error.response.statusText,
          Data: error.response.data
        });
      } else if (error.request) {
        console.error('Request Error:', {
          message: 'No response received from server',
          request: error.request
        });
      } else {
        console.error('General Error:', {
          message: error.message,
          stack: error.stack
        });
      }
    } catch (loggingError) {
      console.error('Error while logging API error:', loggingError);
    }
    console.groupEnd();
    return Promise.reject(error);
  }
);

export default apiClient;
