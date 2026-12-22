import apiClient from './api.service';
import { API_ENDPOINTS } from '../config/api.config';
import authService from './auth.service';

class DashboardService {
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

  async getDashboardItems(params = {}) {
    const requestId = 'get-dashboard-items';
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.get(`${API_ENDPOINTS.DASHBOARD.BASE}/${vendorId}`, {
          params: {
            ...params
          },
          signal: controller.signal
        });
        
        return response.data?.data || [];
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return [];
      }
      console.error('Error fetching dashboard items:', error);
      throw error;
    }
  }

  async addDashboardItem(data) {
    const requestId = 'add-dashboard-item';
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const requestData = {
        vendorId,
        title: data.title,
        products: data.products,
        metadata: {
          position: 0
        }
      };

      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.post(API_ENDPOINTS.DASHBOARD.BASE, requestData, {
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
      console.error('Error adding dashboard item:', error);
      throw error;
    }
  }

  async editDashboardItem(itemId, data) {
    const requestId = `edit-dashboard-item-${itemId}`;
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const requestData = {
        vendorId,
        title: data.title,
        products: data.products,
        metadata: {
          position: 0
        }
      };

      console.log('Updating dashboard item with data:', requestData);

      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.put(`${API_ENDPOINTS.DASHBOARD.BASE}/${itemId}`, requestData, {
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
      console.error('Error editing dashboard item:', error);
      throw error;
    }
  }

  async removeDashboardItem(itemId) {
    const requestId = `remove-dashboard-item-${itemId}`;
    try {
      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.delete(`${API_ENDPOINTS.DASHBOARD.BASE}/${itemId}`, {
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
      console.error('Error removing dashboard item:', error);
      throw error;
    }
  }
}

export default new DashboardService();
