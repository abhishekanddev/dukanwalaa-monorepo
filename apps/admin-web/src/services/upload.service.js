import apiClient from './api.service';
import { API_ENDPOINTS } from '../config/api.config';

class UploadService {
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

  async uploadFile(file) {
    const requestId = `upload-${file.name}-${Date.now()}`;
    try {
      const formData = new FormData();
      formData.append('file', file);

      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.post(`${API_ENDPOINTS.FILE_UPLOAD}`, formData, {
          headers: {
            'Content-Type': 'multipart/form-data',
          },
          signal: controller.signal,
          onUploadProgress: (progressEvent) => {
            const percentCompleted = Math.round((progressEvent.loaded * 100) / progressEvent.total);
            console.log(`Upload progress: ${percentCompleted}%`);
          }
        });

        return response.data;
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      if (error.name === 'AbortError') {
        console.log('Upload was cancelled');
        return null;
      }
      console.error('Error uploading file:', error);
      throw error;
    }
  }

  cancelUpload(fileName) {
    const uploadRequests = Array.from(this.pendingRequests.entries())
      .filter(([key]) => key.startsWith(`upload-${fileName}`));
    
    uploadRequests.forEach(([key, controller]) => {
      controller.abort();
      this.pendingRequests.delete(key);
    });
  }
}

export default new UploadService();
