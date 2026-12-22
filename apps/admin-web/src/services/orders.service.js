import apiClient from './api.service';
import { API_ENDPOINTS } from '../config/api.config';
import authService from './auth.service';
import { Order, ORDER_STATUS } from '../models/Order';

class OrdersService {
  constructor() {
    this.cache = new Map();
    this.pendingRequests = new Map();
    this.maxRetries = 3;
    this.cacheTimeout = 5 * 60 * 1000; // 5 minutes
  }

  // Cache management
  getCached(key) {
    const cached = this.cache.get(key);
    if (!cached) return null;

    const { data, timestamp } = cached;
    const isExpired = Date.now() - timestamp > this.cacheTimeout;
    
    if (isExpired) {
      this.cache.delete(key);
      return null;
    }

    return data;
  }

  setCache(key, data) {
    this.cache.set(key, {
      data,
      timestamp: Date.now()
    });
  }

  clearCache() {
    this.cache.clear();
  }

  // Request management
  createAbortController(requestId) {
    const existingRequest = this.pendingRequests.get(requestId);
    if (existingRequest) {
      if (existingRequest.signal && !existingRequest.signal.aborted) {
        return existingRequest;
      }
      this.pendingRequests.delete(requestId);
    }

    const controller = new AbortController();
    this.pendingRequests.set(requestId, controller);
    return controller;
  }

  cleanup(requestId) {
    if (this.pendingRequests.has(requestId)) {
      this.pendingRequests.delete(requestId);
    }
  }

  async retryRequest(fn, retries = this.maxRetries) {
    for (let i = 0; i < retries; i++) {
      try {
        return await fn();
      } catch (error) {
        if (i === retries - 1) throw error;
        const delay = Math.min(1000 * Math.pow(2, i), 10000);
        await new Promise(resolve => setTimeout(resolve, delay));
      }
    }
  }

  async getAllOrders() {
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const cacheKey = `all-orders-${vendorId}`;
      const cached = this.getCached(cacheKey);
      if (cached) return cached;

      const controller = this.createAbortController(cacheKey);

      try {
        const response = await this.retryRequest(async () => {
          return await apiClient.get(API_ENDPOINTS.ORDERS.ALL(vendorId), {
            signal: controller.signal
          });
        });
        
        const orders = response.data.data?.map(order => new Order(order)) || [];
        this.setCache(cacheKey, orders);
        console.log('All orders processed:', orders);
        
        return orders;
      } finally {
        this.cleanup(cacheKey);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return [];
      }
      console.error('Error fetching completed orders:', error);
      throw error;
    }
  }

  async getNewOrders() {
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const cacheKey = `new-orders-${vendorId}`;
      const cached = this.getCached(cacheKey);
      if (cached) return cached;

      const controller = this.createAbortController(cacheKey);

      try {
        const response = await this.retryRequest(async () => {
          return await apiClient.get(API_ENDPOINTS.ORDERS.NEW(vendorId), {
            signal: controller.signal
          });
        });
        
        const orders = response.data.data?.map(order => new Order(order)) || [];
        this.setCache(cacheKey, orders);
        console.log('New orders processed:', orders);
        
        return orders;
      } finally {
        this.cleanup(cacheKey);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return [];
      }
      console.error('Error fetching new orders:', error);
      throw error;
    }
  }

  async getInProgressOrders() {
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const cacheKey = `in-progress-orders-${vendorId}`;
      const cached = this.getCached(cacheKey);
      if (cached) return cached;

      const controller = this.createAbortController(cacheKey);

      try {
        const response = await this.retryRequest(async () => {
          return await apiClient.get(API_ENDPOINTS.ORDERS.IN_PROGRESS(vendorId), {
            signal: controller.signal
          });
        });
        
        const orders = response.data.data?.map(order => new Order(order)) || [];
        this.setCache(cacheKey, orders);
        console.log('In-progress orders processed:', orders);
        
        return orders;
      } finally {
        this.cleanup(cacheKey);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return [];
      }
      console.error('Error fetching in-progress orders:', error);
      throw error;
    }
  }

  async getCompletedOrders() {
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const cacheKey = `completed-orders-${vendorId}`;
      const cached = this.getCached(cacheKey);
      if (cached) return cached;

      const controller = this.createAbortController(cacheKey);

      try {
        const response = await this.retryRequest(async () => {
          return await apiClient.get(API_ENDPOINTS.ORDERS.COMPLETED(vendorId), {
            signal: controller.signal
          });
        });
        
        const orders = response.data.data?.map(order => new Order(order)) || [];
        this.setCache(cacheKey, orders);
        console.log('Completed orders processed:', orders);
        
        return orders;
      } finally {
        this.cleanup(cacheKey);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return [];
      }
      console.error('Error fetching completed orders:', error);
      throw error;
    }
  }

  async updateOrderStatus(orderId, orderStatus, options = {}) {
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const requestId = `update-order-${orderId}`;
      const controller = this.createAbortController(requestId);

      try {
        // Make the API call to update the order status
        const response = await this.retryRequest(async () => {
          return await apiClient.post(API_ENDPOINTS.ORDERS.UPDATE, {
            orderId,
            orderStatus,
            rejectionReason: options.rejectionReason
          }, {
            signal: controller.signal
          });
        });

        // Clear cache to ensure fresh data on next fetch
        this.clearCache();

        // Return the updated order data
        if (response.data && response.data.data) {
          return new Order(response.data.data);
        }

        // If no data in response, return a basic success response
        return {
          success: true,
          orderId,
          orderStatus
        };
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      console.error('Error updating order status:', error);
      throw error;
    }
  }

  async getOrderDetails(orderId) {
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const cacheKey = `order-details-${vendorId}-${orderId}`;
      const cached = this.getCached(cacheKey);
      if (cached) return cached;

      const controller = this.createAbortController(cacheKey);

      try {
        const response = await this.retryRequest(async () => {
          return await apiClient.get(`${API_ENDPOINTS.ORDERS.BASE}/${orderId}`, {
            params: { vendorId },
            signal: controller.signal
          });
        });
        
        const order = new Order(response.data.data);
        this.setCache(cacheKey, order);
        console.log('Order details processed:', order);
        
        return order;
      } finally {
        this.cleanup(cacheKey);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      console.error('Error fetching order details:', error);
      throw error;
    }
  }

  async searchOrders(query) {
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const cacheKey = `search-${vendorId}-${query}`;
      const cached = this.getCached(cacheKey);
      if (cached) return cached;

      const controller = this.createAbortController(cacheKey);

      try {
        const response = await this.retryRequest(async () => {
          return await apiClient.get(API_ENDPOINTS.ORDERS.SEARCH, {
            params: { 
              vendorId,
              query 
            },
            signal: controller.signal
          });
        });
        
        const orders = response.data.data?.map(order => new Order(order)) || [];
        this.setCache(cacheKey, orders);
        console.log('Search results processed:', orders);
        
        return orders;
      } finally {
        this.cleanup(cacheKey);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return [];
      }
      console.error('Error searching orders:', error);
      throw error;
    }
  }

  async getOrdersByStatus(status) {
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const cacheKey = `orders-by-status-${vendorId}-${status}`;
      const cached = this.getCached(cacheKey);
      if (cached) return cached;

      const controller = this.createAbortController(cacheKey);

      try {
        const response = await this.retryRequest(async () => {
          return await apiClient.get(`${API_ENDPOINTS.ORDERS.BASE}?status=${status}`, {
            params: { vendorId },
            signal: controller.signal
          });
        });
        
        const orders = response.data.data?.map(order => new Order(order)) || [];
        this.setCache(cacheKey, orders);
        console.log(`Orders with status ${status} processed:`, orders);
        
        return orders;
      } finally {
        this.cleanup(cacheKey);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return [];
      }
      console.error(`Error fetching orders with status ${status}:`, error);
      throw error;
    }
  }

  // Helper methods
  formatCurrency(amount) {
    return Order.formatCurrency(amount);
  }
}

export default new OrdersService();
