import apiClient from './api.service';
import { API_ENDPOINTS } from '../config/api.config';
import authService from './auth.service';

class CategoriesService {
  constructor() {
    this.cache = {
      data: null,
      timestamp: null,
      expirationTime: 30 * 60 * 1000 // 30 minutes in milliseconds
    };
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

  isCacheValid() {
    if (!this.cache.data || !this.cache.timestamp) {
      return false;
    }

    const now = Date.now();
    const timeDiff = now - this.cache.timestamp;
    return timeDiff < this.cache.expirationTime;
  }

  getCachedData() {
    if (this.isCacheValid()) {
      console.log('Using cached categories data');
      return Promise.resolve(this.cache.data);
    }
    return null;
  }

  setCacheData(data) {
    this.cache.data = data;
    this.cache.timestamp = Date.now();
    try {
      localStorage.setItem('categories_cache', JSON.stringify({
        data,
        timestamp: this.cache.timestamp
      }));
    } catch (error) {
      console.warn('Failed to store categories in localStorage:', error);
    }
  }

  loadCacheFromStorage() {
    try {
      const stored = localStorage.getItem('categories_cache');
      if (stored) {
        const { data, timestamp } = JSON.parse(stored);
        this.cache.data = data;
        this.cache.timestamp = timestamp;
      }
    } catch (error) {
      console.warn('Failed to load categories from localStorage:', error);
    }
  }

  clearCache() {
    this.cache.data = null;
    this.cache.timestamp = null;
    try {
      localStorage.removeItem('categories_cache');
    } catch (error) {
      console.warn('Failed to clear categories cache from localStorage:', error);
    }
  }

  async getCategories(forceRefresh = false) {
    const requestId = 'get-categories';
    try {
      if (!this.cache.data && !this.cache.timestamp) {
        this.loadCacheFromStorage();
      }

      if (!forceRefresh) {
        const cachedData = this.getCachedData();
        if (cachedData) {
          return cachedData;
        }
      }

      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const controller = this.createAbortController(requestId);

      try {
        console.log('Fetching fresh categories data');
        const response = await apiClient.get(`${API_ENDPOINTS.CATEGORIES}/${vendorId}`, {
          signal: controller.signal
        });
        const data = response.data.data || [];
        
        this.setCacheData(data);
        return data;
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        if (this.cache.data) {
          return this.cache.data;
        }
        return null;
      }
      if (this.cache.data) {
        console.warn('Failed to fetch fresh categories, using cached data:', error);
        return this.cache.data;
      }
      console.error('Error fetching categories:', error);
      throw error;
    }
  }

  async refreshCategories() {
    return this.getCategories(true);
  }

  async createCategory(categoryData) {
    const requestId = 'create-category';
    try {
      const controller = this.createAbortController(requestId);

      try {
        console.log('Creating category with data:', categoryData);
        const response = await apiClient.post(API_ENDPOINTS.CATEGORIES, categoryData, {
          signal: controller.signal
        });

        this.clearCache();
        return response.data;
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      console.error('Error creating category:', error);
      throw error;
    }
  }

  async deleteCategory(categoryId) {
    const requestId = `delete-category-${categoryId}`;
    try {
      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.delete(`${API_ENDPOINTS.CATEGORIES}/${categoryId}`, {
          signal: controller.signal
        });

        this.clearCache();
        return response.data;
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      console.error('Error deleting category:', error);
      throw error;
    }
  }

  async editCategory(categoryId, categoryData) {
    const requestId = `edit-category-${categoryId}`;
    try {
      const controller = this.createAbortController(requestId);

      try {
        console.log('Updating category with data:', categoryData);
        const response = await apiClient.put(`${API_ENDPOINTS.CATEGORIES}/${categoryId}`, categoryData, {
          signal: controller.signal
        });

        this.clearCache();
        return response.data;
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      console.error('Error editing category:', error);
      throw error;
    }
  }
}

const categoriesService = new CategoriesService();
categoriesService.loadCacheFromStorage();
export default categoriesService;
