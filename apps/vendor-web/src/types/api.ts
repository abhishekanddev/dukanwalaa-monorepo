export interface ApiResponse<T> {
  status: boolean;
  message: string;
  data: T;
}

export interface OtpResponse {
  order_id: string;
}

export interface VendorProfile {
  aadhaar: string;
  balanceAmount: number;
  businessAddress: string;
  businessLogo: string;
  businessMobile: string;
  businessName: string;
  businessPinCode: number;
  closedDays: string[];
  createdAt: number;
  deliveryCharge: number;
  deliveryRadius: number;
  deliveryTime: {
    maxDeliveryTime: number;
    minDeliveryTime: number;
  };
  email: string;
  freeDeliveryOrderAmount: number;
  fssai: string;
  gstin: string;
  id: string;
  isStoreOpen: boolean;
  location: {
    coordinates: number[];
    type: string;
  };
  minOrderSizeAmount: number;
  mobile: string;
  name: string;
  orderAcceptanceTimings: {
    day: string;
    endTime: string;
    startTime: string;
  }[];
  pan: string;
  paymentModes: string[];
  permissions: {
    canAcceptOrder: boolean;
    canDeliverOrders: boolean;
    canManageStock: boolean;
  };
  platformFee: number;
  reasonForClosure?: string;
  status: string;
  subscription: string;
  updatedAt: number;
}

export interface LoginResponse {
  vendor: VendorProfile;
  token: string;
}

export interface Product {
  id?: string;
  vendorId?: string;
  sku?: string;
  name: string;
  description: string;
  categoryIds: string[];
  price: string;
  discountPrice?: string;
  stock: number;
  images: string[];
  mainImageUrl?: string;
  isActive?: boolean;
  taxRate?: number;
  unit: string;
  productType?: string;
  attributes?: Record<string, string>;
  createdAt?: number;
  updatedAt?: number;
}

export interface ProductListResponse {
  data: {
    filters: {
      categoryIds: string;
      maxPrice: number;
      minPrice: number;
      search: string;
    };
    metadata: {
      currentPage: number;
      hasNextPage: boolean;
      hasPrevPage: boolean;
      itemsPerPage: number;
      totalItems: number;
      totalPages: number;
    };
    products: Product[];
    sorting: {
      field: string;
      order: string;
    };
  };
}

export interface OrderProduct {
  id?: string;
  name: string;
  price: string;
  discountPrice?: string;
  image: string;
  taxRate?: number;
  unit: string;
  quantity: number;
}

export interface AppliedCoupon {
  id: string;
  code: string;
  description?: string;
  discountType: 'fixed' | 'percentage' | 'free_product';
  discountValue: number;
  discountAmount?: number;
  rewardProductId?: string;
  rewardProductName?: string;
  rewardProductImage?: string;
}

export interface Order {
  id: string;
  customerId: string;
  vendorId: string;
  products: OrderProduct[];
  subTotal: number;
  discount: number;
  totalAmount: number;
  cod: boolean;
  createdAt: number;
  orderStatus: string;
  address: string;
  name: string;
  mobile: string;
  updatedAt: number;
  latitude: number;
  longitude: number;
  coupon?: AppliedCoupon;
}

export interface OrdersResponse {
  data: Order[];
  filters: {
    search: string;
  };
  metadata: {
    currentPage: number;
    hasNextPage: boolean;
    hasPrevPage: boolean;
    itemsPerPage: number;
    totalItems: number;
    totalPages: number;
  };
  sorting: {
    field: string;
    order: string;
  };
}

export interface Category {
  id: string;
  vendorId: string;
  name: string;
  imageUrl: string;
  createdAt: number;
  updatedAt: number;
  productCount: number;
  isActive: boolean;
  position: number;
}

export interface Coupon {
  id?: string;
  vendorId?: string;
  code: string;
  description?: string;
  discountType: 'percentage' | 'fixed' | 'free_product';
  discountValue: number;
  maxDiscount?: number;
  minCartValue?: number;
  userEligibility: 'all' | 'new' | 'specific';
  eligibleUsers?: string[];
  validFrom: number | string;
  validTill: number | string;
  usageLimit?: number;
  userUsageLimit?: number;
  rewardProductId?: string;
  rewardProductName?: string;
  rewardProductImage?: string;
  rewardTriggerValue?: number;
  isActive: boolean;
  discountAmount?: number;
  createdAt?: number;
  updatedAt?: number;
}

export interface CouponListResponse {
  data: Coupon[];
  metadata: {
    currentPage: number;
    hasNextPage: boolean;
    hasPrevPage: boolean;
    itemsPerPage: number;
    totalItems: number;
    totalPages: number;
  };
}

export interface CustomerAddress {
  customerId: string;
  line1: string;
  line2: string;
  city: string;
  state: string;
  country: string;
  postalCode: string;
  latitude?: number;
  longitude?: number;
  isDefault: boolean;
  createdAt: number;
  updatedAt: number;
}

export interface Customer {
  id: string;
  firstName: string;
  lastName: string;
  displayName: string;
  mobile: string;
  email: string;
  reference: string;
  status: string;
  orderCount: number;
  addressList: CustomerAddress[];
  fcmToken: string;
  createdAt: number;
  updatedAt: number;
}

export interface NotificationResponse {
  status: boolean;
  message: string;
  data: {
    sentTokens: number;
  };
}
