import apiClient from './api.service';
import { API_ENDPOINTS } from '../config/api.config';

class AuthService {
  constructor() {
    this.pendingRequests = new Map();
    this.sendOTP = this.sendOTP.bind(this);
    this.verifyOTP = this.verifyOTP.bind(this);
    this.getToken = this.getToken.bind(this);
    this.logout = this.logout.bind(this);
    this.isAuthenticated = this.isAuthenticated.bind(this);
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

  // Send OTP
  async sendOTP(phoneNumber) {
    const requestId = `send-otp-${phoneNumber}`;
    console.group('📱 Send OTP Request');
    try {
      console.log('Sending OTP to:', phoneNumber);
      
      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.get(`${API_ENDPOINTS.AUTH.SEND_OTP}/${phoneNumber}`, {
          signal: controller.signal
        });
        
        console.log('Send OTP Response:', response.data);
        
        if (response.data.status && response.data.data?.order_id) {
          // Store both phone number and orderId for verification
          localStorage.setItem('tempOrderId', response.data.data.order_id);
          localStorage.setItem('tempPhoneNumber', phoneNumber);
          
          return {
            success: true,
            message: response.data.message,
            orderId: response.data.data.order_id
          };
        } else {
          throw new Error(response.data.message || 'Failed to send OTP');
        }
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      console.error('Send OTP Error:', error);
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      if (error.code === 'ERR_NETWORK' && localStorage.getItem('tempOrderId')) {
        return {
          success: true,
          message: 'OTP sent successfully',
          orderId: localStorage.getItem('tempOrderId')
        };
      }
      throw error;
    } finally {
      console.groupEnd();
    }
  }

  // Verify OTP
  async verifyOTP(otp) {
    const requestId = `verify-otp-${otp}`;
    console.group('🔐 Verify OTP Request');
    try {
      const orderId = localStorage.getItem('tempOrderId');
      const mobile = localStorage.getItem('tempPhoneNumber');

      if (!orderId || !mobile) {
        throw new Error('Missing verification details. Please request OTP again.');
      }

      console.log('Verifying OTP with:', { mobile, orderId, otp });

      const controller = this.createAbortController(requestId);

      try {
        const response = await apiClient.post(API_ENDPOINTS.AUTH.VERIFY_OTP, {
          mobile,
          orderId,
          otp
        }, {
          signal: controller.signal
        });

        console.log('Verify OTP Response:', response.data);

        // Clear temporary storage
        localStorage.removeItem('tempOrderId');
        localStorage.removeItem('tempPhoneNumber');

        if (response.data.status && response.data.data?.token) {
          const { vendor, token } = response.data.data;
          
          // Store authentication token
          localStorage.setItem('token', token);
          
          // Store vendor data
          localStorage.setItem('vendorId', vendor.id);
          localStorage.setItem('vendorData', JSON.stringify(vendor));
          
          return {
            success: true,
            message: response.data.message,
            vendor: vendor
          };
        } else {
          throw new Error('Invalid response format from server');
        }
      } finally {
        this.cleanup(requestId);
      }
    } catch (error) {
      console.error('Verify OTP Error:', error);
      // Clear temporary storage on error
      localStorage.removeItem('tempOrderId');
      localStorage.removeItem('tempPhoneNumber');
      
      if (error.name === 'AbortError') {
        console.log('Request was cancelled');
        return null;
      }
      
      throw {
        message: error.response?.data?.message || 'Failed to verify OTP',
        status: error.response?.status,
        originalError: error
      };
    } finally {
      console.groupEnd();
    }
  }

  getToken() {
    return localStorage.getItem('token');
  }

  getVendorId() {
    return localStorage.getItem('vendorId');
  }

  getVendorData() {
    const vendorData = localStorage.getItem('vendorData');
    return vendorData ? JSON.parse(vendorData) : null;
  }

  getVendorPermissions() {
    const vendorData = this.getVendorData();
    return vendorData?.permissions || {
      canAcceptOrder: false,
      canDeliverOrders: false,
      canManageStock: false
    };
  }

  getBusinessInfo() {
    const vendorData = this.getVendorData();
    return vendorData ? {
      name: vendorData.businessName,
      address: vendorData.businessAddress,
      mobile: vendorData.businessMobile,
      pinCode: vendorData.businessPinCode,
      deliveryCharge: vendorData.deliveryCharge,
      deliveryRadius: vendorData.deliveryRadius,
      minOrderSize: vendorData.minOrderSizeAmount,
      freeDeliveryAmount: vendorData.freeDeliveryOrderAmount
    } : null;
  }

  logout() {
    // Clear all auth-related data
    localStorage.removeItem('token');
    localStorage.removeItem('vendorId');
    localStorage.removeItem('vendorData');
    localStorage.removeItem('tempOrderId');
    localStorage.removeItem('tempPhoneNumber');
    window.location.href = '/login';
  }

  isAuthenticated() {
    return !!this.getToken();
  }
}

const authService = new AuthService();
export default authService;
