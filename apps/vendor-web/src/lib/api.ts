
import { ApiResponse, Product, ProductListResponse, LoginResponse, OrdersResponse, OtpResponse, Order, Coupon, CouponListResponse, Customer, NotificationResponse } from '@/types/api';

const API_BASE_URL = import.meta.env.VITE_API_URL || 'https://api.dukanwalaa.com/api/v1';

export async function sendOtp(mobile: string) {
  try {
    const response = await fetch(`${API_BASE_URL}/vendor/sendotp/${mobile}`, {
      method: 'POST',
      headers: { 
        'Accept': 'application/json'
      },
    });
    
    const data = await response.json();
    console.log('sendOtp response:', data); // Log the response data

    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }
    
    return data;
  } catch (error) {
    console.error('API Error:', error);
    throw error;
  }
}

export async function verifyOtp(mobile: string, otp: string, orderId: string) {
  const response = await fetch(`${API_BASE_URL}/vendor/verifyotp`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ mobile, otp, orderId }),
  });
  
  const data = await response.json();
  console.log('verifyOtp response:', data);
  return data;
}

export async function getDashboardData() {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/vendor/dashboard`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  return response.json();
}

export async function getOrderDetails(orderId: string) {
  console.log(`Fetching order details for order ID: ${orderId}`);
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/order/${orderId}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  return response.json();
}

export async function getOrders(status: string, page: number = 1): Promise<{ data: { data: Order[] } }> {
  const token = localStorage.getItem('token');
  const response = await fetch(
    `${API_BASE_URL}/order/vendor/list?orderStatus=${status}&page=${page}`,
    {
      headers: {
        Authorization: `Bearer ${token}`,
      },
    }
  );
  return response.json();
}

export async function updateOrderStatus(orderId: string, orderStatus: string, reason?: string) {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/order/vendor/update`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ orderId, orderStatus, reason }),
  });
  
  const data = await response.json();
  console.log('updateOrderStatus response:', data);
  return data;
}

export async function getProductById(productId: string) {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/product/id/${productId}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });

  const data = await response.json();
  console.log('getProductById response:', data);
  return data;
}

export async function checkUniqueProduct(name: string): Promise<ApiResponse<Product[]>> {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/product/uniqueProduct?name=${encodeURIComponent(name)}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  
  const data = await response.json();
  console.log('checkUniqueProduct response:', data);
  return data;
}

export async function getProducts(params?: { search?: string; page?: number; limit?: number; id?: string }) {
  const token = localStorage.getItem('token');
  const queryString = new URLSearchParams({
    ...(params?.search ? { search: params.search } : {}),
    ...(params?.page ? { page: params.page.toString() } : {}),
    ...(params?.limit ? { limit: params.limit.toString() } : {}),
    ...(params?.id ? { id: params.id } : {}),
  }).toString();
  
  const url = `${API_BASE_URL}/product/list/vendor${queryString ? `?${queryString}` : ''}`;
  
  const response = await fetch(url, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  return response.json();
}

export async function updateProductStatus(productId: string, isActive: boolean) {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/product/updateStatus`, {
    method: 'PUT', // Changed from POST to PUT
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ productId, isActive }),
  });
  return response.json();
}

export async function addProduct(productData: Partial<Product>) {
  const token = localStorage.getItem('token');
  
  // Transform categoryIds to categoryIDs for API compatibility
  const transformedData = {
    ...productData,
    categoryIDs: productData.categoryIds || []
  };
  
  // Remove the old categoryIds key
  if ('categoryIds' in transformedData) {
    delete transformedData.categoryIds;
  }
  
  console.log('Sending product data to API:', transformedData);
  
  const response = await fetch(`${API_BASE_URL}/product`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(transformedData),
  });
  return response.json();
}

export async function updateProduct(id: string, productData: Partial<Product>) {
  const token = localStorage.getItem('token');
  
  // Transform categoryIds to categoryIDs for API compatibility
  const transformedData = {
    ...productData,
    categoryIDs: productData.categoryIds || []
  };
  
  // Remove the old categoryIds key
  if ('categoryIds' in transformedData) {
    delete transformedData.categoryIds;
  }
  
  console.log('Sending product update data to API:', transformedData);
  
  const response = await fetch(`${API_BASE_URL}/product`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ id, ...transformedData }),
  });
  return response.json();
}

export async function getCategories() {
  const token = localStorage.getItem('token');
  const vendorId = localStorage.getItem('vendorId');
  
  if (!vendorId) {
    console.error('Vendor ID not found in localStorage');
    return { data: [] };
  }
  
  const response = await fetch(`${API_BASE_URL}/category/${vendorId}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  
  const data = await response.json();
  console.log('Categories data:', data);
  return data;
}

export async function addCategory(data: { name: string; imageUrl: string }) {
  const token = localStorage.getItem('token');
  const vendorId = localStorage.getItem('vendorId');
  const response = await fetch(`${API_BASE_URL}/category`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ ...data, vendorId }),
  });
  return response.json();
}

export async function updateCategory(id: string, data: { name: string; imageUrl: string; isActive: boolean }) {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/category/${id}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(data),
  });
  return response.json();
}

export async function deleteCategory(id: string) {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/category/${id}`, {
    method: 'DELETE',
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  return response.json();
}

// Coupon API functions
export async function getCoupons(page: number = 1, limit: number = 10): Promise<CouponListResponse> {
  const token = localStorage.getItem('token');
  const response = await fetch(
    `${API_BASE_URL}/coupon/list?page=${page}&limit=${limit}`,
    {
      headers: {
        Authorization: `Bearer ${token}`,
      },
    }
  );
  return response.json();
}

export async function getCouponsByVendorId(vendorId: string, page: number = 1, limit: number = 10): Promise<CouponListResponse> {
  const token = localStorage.getItem('token');
  const response = await fetch(
    `${API_BASE_URL}/coupon/vendor/${vendorId}?page=${page}&limit=${limit}`,
    {
      headers: {
        Authorization: `Bearer ${token}`,
      },
    }
  );
  return response.json();
}

export async function getCouponById(id: string): Promise<{ data: Coupon }> {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/coupon/${id}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  return response.json();
}

export async function createCoupon(couponData: Partial<Coupon>): Promise<ApiResponse<Coupon>> {
  const token = localStorage.getItem('token');
  
  console.log('Creating coupon with data:', couponData);
  
  // Always ensure these fields are explicitly included in free product coupons
  const payload = {
    ...couponData,
  };
  
  if (couponData.discountType === 'free_product') {
    if (!couponData.rewardProductName || !couponData.rewardProductImage) {
      console.warn('Free product coupon missing name or image!', {
        rewardProductId: couponData.rewardProductId,
        rewardProductName: couponData.rewardProductName,
        rewardProductImage: couponData.rewardProductImage
      });
    }
  }
  
  console.log('Final API payload for creating coupon:', payload);
  
  const response = await fetch(`${API_BASE_URL}/coupon/create`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(payload),
  });
  
  const responseData = await response.json();
  console.log('Create coupon response:', responseData);
  return responseData;
}

export async function updateCoupon(id: string, couponData: Partial<Coupon>): Promise<ApiResponse<Coupon>> {
  const token = localStorage.getItem('token');
  
  console.log('Updating coupon with data:', { id, ...couponData });
  
  // Ensure the ID is included in the payload
  const payload = {
    id,
    ...couponData,
  };
  
  if (couponData.discountType === 'free_product') {
    if (!couponData.rewardProductName || !couponData.rewardProductImage) {
      console.warn('Free product coupon missing name or image!', {
        rewardProductId: couponData.rewardProductId,
        rewardProductName: couponData.rewardProductName,
        rewardProductImage: couponData.rewardProductImage
      });
    }
  }
  
  console.log('Final API payload for updating coupon:', payload);
  
  const response = await fetch(`${API_BASE_URL}/coupon/edit`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(payload),
  });
  
  const responseData = await response.json();
  console.log('Update coupon response:', responseData);
  return responseData;
}

// Replace the deleteCoupon function with the updated API endpoint
export async function deleteCoupon(id: string): Promise<ApiResponse<any>> {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/coupon/${id}`, {
    method: 'DELETE',
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  return response.json();
}

// Customer API functions
export async function getCustomersByPincode(): Promise<{ data: Customer[] }> {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_BASE_URL}/vendor/customers/by-pincode`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  
  const data = await response.json();
  console.log('Customers data:', data);
  return data;
}

// Notification API functions
export async function sendNotifications(notificationData: {
  title: string;
  body: string;
  customerIds: string[];
  imageUrl?: string;
}): Promise<NotificationResponse> {
  const token = localStorage.getItem('token');
  
  console.log('Sending notification with data:', notificationData);
  
  const response = await fetch(`${API_BASE_URL}/notification/send-multiple-customers`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(notificationData),
  });
  
  const data = await response.json();
  console.log('Send notification response:', data);
  return data;
}
