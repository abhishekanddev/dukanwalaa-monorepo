const API_BASE_URL = import.meta.env.VITE_API_URL || 'https://api.dukanwalaa.com/api/v1';
const IS_DEV = import.meta.env.VITE_ENV === 'development';

// Order Status Constants
export const ORDER_STATUS = {
  NEW: 'AWAITING_CONFIRMATION',
  IN_PROGRESS: 'IN_PROGRESS',
  OUT_FOR_DELIVERY: 'OUT_FOR_DELIVERY',
  COMPLETED: 'COMPLETED',
  CANCELLED: 'CANCELLED',
  REJECTED: 'REJECTED'
};

export const API_ENDPOINTS = {
  // Vendor Auth endpoints
  AUTH: {
    SEND_OTP: `${API_BASE_URL}/vendor/sendotp`,
    VERIFY_OTP: `${API_BASE_URL}/vendor/verifyotp`,
  },
  // Categories endpoint
  CATEGORIES: `${API_BASE_URL}/category`,
  // Dashboard endpoints
  DASHBOARD: {
    BASE: `${API_BASE_URL}/dashboard`,
    LIST: `${API_BASE_URL}/dashboard/products`,
  },
  // Order endpoints
  ORDERS: {
    BASE: `${API_BASE_URL}/order/orders`,
    ALL: (userId) => `${API_BASE_URL}/order/vendor/list`,
    NEW: (userId) => `${API_BASE_URL}/order/vendor/list?orderStatus=${ORDER_STATUS.NEW}`,
    IN_PROGRESS: (userId) => `${API_BASE_URL}/order/vendor/list?orderStatus=${ORDER_STATUS.IN_PROGRESS}`,
    COMPLETED: (userId) => `${API_BASE_URL}/order/vendor/list?orderStatus=${ORDER_STATUS.COMPLETED}`,
    SEARCH: `${API_BASE_URL}/order/orders/search`,
    UPDATE: `${API_BASE_URL}/order/vendor/update`,
  },
  // Product endpoints
  PRODUCTS: {
    BASE: `${API_BASE_URL}/product`,
    LIST: `${API_BASE_URL}/product/list/vendor`,
    UPDATE: `${API_BASE_URL}/product`,
  },
  // Customer endpoints
  CUSTOMERS: {
    ALL: `${API_BASE_URL}/customers`,
    SEARCH: `${API_BASE_URL}/customers/search`,
  },
};

export const API_CONFIG = {
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json'
  },
  withCredentials: true
};

// Log configuration in development
if (IS_DEV) {
  console.log('🔧 API Configuration:', {
    BASE_URL: API_BASE_URL,
    ENV: import.meta.env.VITE_ENV,
  });
}
