import apiClient from './api.service';
import { API_ENDPOINTS } from '../config/api.config';

class CustomersService {
  constructor() {
    this.pendingRequests = new Map();
  }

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

  async getAllCustomers() {
    const requestId = 'get-all-customers';
    try {
      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.get(API_ENDPOINTS.CUSTOMERS.ALL, {
          signal: controller.signal
        });
        return response.data;
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      throw error;
    }
  }

  async searchCustomers(query) {
    const requestId = `search-customers-${query}`;
    try {
      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.get(API_ENDPOINTS.CUSTOMERS.SEARCH, {
          params: { query },
          signal: controller.signal
        });
        return response.data;
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      throw error;
    }
  }

  async getCustomerDetails(customerId) {
    const requestId = `customer-details-${customerId}`;
    try {
      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.get(`${API_ENDPOINTS.CUSTOMERS.ALL}/${customerId}`, {
          signal: controller.signal
        });
        return response.data;
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      throw error;
    }
  }

  async getCustomerOrders(customerId) {
    const requestId = `customer-orders-${customerId}`;
    try {
      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.get(`${API_ENDPOINTS.CUSTOMERS.ALL}/${customerId}/orders`, {
          signal: controller.signal
        });
        return response.data;
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      throw error;
    }
  }

  async updateCustomerStatus(customerId, status) {
    const requestId = `update-customer-status-${customerId}`;
    try {
      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.put(`${API_ENDPOINTS.CUSTOMERS.ALL}/${customerId}/status`, {
          status
        }, {
          signal: controller.signal
        });
        return response.data;
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      throw error;
    }
  }
}

export default new CustomersService();
