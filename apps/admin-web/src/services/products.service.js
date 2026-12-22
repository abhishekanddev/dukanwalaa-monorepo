import apiClient from './api.service';
import { API_ENDPOINTS } from '../config/api.config';
import authService from './auth.service';

class ProductsService {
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

  async getAllProducts(params = {}) {
    const requestId = 'get-products';
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const {
        page = 1,
        limit = 12,
        search = '',
        category = '',
        minPrice = 0,
        isActive = true
      } = params;

      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.get(API_ENDPOINTS.PRODUCTS.LIST, {
          params: {
            vendorId,
            page,
            limit,
            search,
            ...(category && { category }),
            ...(minPrice > 0 && { minPrice }),
            isActive
          },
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
      console.error('Error fetching products:', error);
      throw error;
    }
  }

  async addProduct(productData) {
    const requestId = 'add-product';
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      if (productData instanceof FormData) {
        productData.append('vendorId', vendorId);
      } else {
        productData.vendorId = vendorId;
      }

      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.post(API_ENDPOINTS.PRODUCTS.BASE, productData, {
          headers: {
            'Content-Type': productData instanceof FormData ? 'multipart/form-data' : 'application/json'
          },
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
      console.error('Error adding product:', error);
      throw error;
    }
  }

  async editProduct(productId, productData) {
    const requestId = `edit-product-${productId}`;
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      if (productData instanceof FormData) {
        productData.append('vendorId', vendorId);
      } else {
        productData.vendorId = vendorId;
      }

      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.put(API_ENDPOINTS.PRODUCTS.UPDATE, productData, {
          headers: {
            'Content-Type': productData instanceof FormData ? 'multipart/form-data' : 'application/json'
          },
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
      console.error('Error updating product:', error);
      throw error;
    }
  }

  async deleteProduct(productId) {
    const requestId = `delete-product-${productId}`;
    try {
      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.delete(`${API_ENDPOINTS.PRODUCTS.BASE}/${productId}`, {
          data: { vendorId },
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
      console.error('Error deleting product:', error);
      throw error;
    }
  }
}

export default new ProductsService();
