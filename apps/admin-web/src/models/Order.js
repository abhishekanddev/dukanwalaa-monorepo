// Order status constants
export const ORDER_STATUS = {
  NEW: 'AWAITING_CONFIRMATION',
  IN_PROGRESS: 'IN_PROGRESS',
  OUT_FOR_DELIVERY: 'OUT_FOR_DELIVERY',
  COMPLETED: 'COMPLETED',
  CANCELLED: 'CANCELLED',
  REJECTED: 'REJECTED'
};

// Order model class
export class Order {
  constructor(data) {
    if (!data || typeof data !== 'object') {
      throw new Error('Invalid order data provided');
    }

    this.validateRequiredFields(data);

    this.id = data.id;
    this.customerId = data.customerId;
    this.vendorId = data.vendorId;
    this.products = this.validateAndFormatProducts(data.products);
    this.subTotal = this.calculateSubTotal();
    this.discount = data.discount || 0;
    this.totalAmount = this.calculateTotalAmount();
    this.cod = Boolean(data.cod);
    this.createdAt = this.validateTimestamp(data.createdAt);
    this.orderStatus = this.validateStatus(data.orderStatus);
    this.address = this.validateAddress(data.address);
    this.name = this.validateName(data.name);
    this.mobile = this.validateMobile(data.mobile);
    this.updatedAt = this.validateTimestamp(data.updatedAt);
    this.platformFee = data.platformFee || 0;
  }

  // Validation methods
  validateRequiredFields(data) {
    const requiredFields = ['id', 'customerId', 'vendorId', 'products', 'totalAmount', 'createdAt', 'orderStatus'];
    const missingFields = requiredFields.filter(field => !data[field]);
    
    if (missingFields.length > 0) {
      throw new Error(`Missing required fields: ${missingFields.join(', ')}`);
    }
  }

  validateAndFormatProducts(products) {
    if (!Array.isArray(products)) {
      throw new Error('Products must be an array');
    }

    return products.map(product => {
      if (!product.id || !product.name || typeof product.quantity !== 'number') {
        throw new Error('Invalid product data');
      }

      return {
        id: product.id,
        name: product.name,
        image: product.image || '',
        discountPrice: Number(product.discountPrice) || 0,
        price: Number(product.price) || 0,
        quantity: Number(product.quantity)
      };
    });
  }

  validateTimestamp(timestamp) {
    const ts = Number(timestamp);
    if (isNaN(ts)) {
      throw new Error('Invalid timestamp');
    }
    return ts;
  }

  validateStatus(status) {
    if (!Object.values(ORDER_STATUS).includes(status)) {
      throw new Error('Invalid order status');
    }
    return status;
  }

  validateAddress(address) {
    if (!address || typeof address !== 'string' || address.trim().length === 0) {
      throw new Error('Invalid address');
    }
    return address.trim();
  }

  validateName(name) {
    if (!name || typeof name !== 'string' || name.trim().length === 0) {
      throw new Error('Invalid name');
    }
    return name.trim();
  }

  validateMobile(mobile) {
    const mobileRegex = /^\d{10}$/;
    if (!mobile || !mobileRegex.test(mobile)) {
      throw new Error('Invalid mobile number');
    }
    return mobile;
  }

  // Calculation methods
  calculateSubTotal() {
    return this.products.reduce((total, product) => {
      const price = Number(product.discountPrice) || Number(product.price) || 0;
      const quantity = Number(product.quantity) || 0;
      return total + (price * quantity);
    }, 0);
  }

  calculateTotalAmount() {
    const subTotal = Number(this.subTotal) || 0;
    const discount = Number(this.discount) || 0;
    const platformFee = Number(this.platformFee) || 0;
    
    return subTotal - discount + platformFee;
  }

  // Getter methods
  getFormattedDate() {
    return new Date(this.createdAt * 1000).toLocaleString();
  }

  getFormattedUpdateDate() {
    return new Date(this.updatedAt * 1000).toLocaleString();
  }

  getSavings() {
    return this.discount || 0;
  }

  getTotalItems() {
    return this.products.reduce((total, product) => {
      const quantity = Number(product.quantity) || 0;
      return total + quantity;
    }, 0);
  }

  getPaymentMethod() {
    return this.cod ? 'Cash on Delivery' : 'Online Payment';
  }

  getStatusColor() {
    switch (this.orderStatus) {
      case ORDER_STATUS.NEW:
        return 'warning';
      case ORDER_STATUS.IN_PROGRESS:
        return 'info';
      case ORDER_STATUS.OUT_FOR_DELIVERY:
        return 'info';
      case ORDER_STATUS.COMPLETED:
        return 'success';
      case ORDER_STATUS.CANCELLED:
        return 'error';
      case ORDER_STATUS.REJECTED:
        return 'error';
      default:
        return 'default';
    }
  }

  getStatusText() {
    switch (this.orderStatus) {
      case ORDER_STATUS.NEW:
        return 'Awaiting Confirmation';
      case ORDER_STATUS.IN_PROGRESS:
        return 'In Progress';
      case ORDER_STATUS.OUT_FOR_DELIVERY:
        return 'Out for Delivery';
      case ORDER_STATUS.COMPLETED:
        return 'Completed';
      case ORDER_STATUS.CANCELLED:
        return 'Cancelled';
      case ORDER_STATUS.REJECTED:
        return 'Rejected';
      default:
        return this.orderStatus;
    }
  }

  // State check methods
  canAccept() {
    return this.orderStatus === ORDER_STATUS.NEW;
  }

  canReject() {
    return this.orderStatus === ORDER_STATUS.NEW;
  }

  canMarkOutForDelivery() {
    return this.orderStatus === ORDER_STATUS.IN_PROGRESS;
  }

  canComplete() {
    return this.orderStatus === ORDER_STATUS.IN_PROGRESS || 
           this.orderStatus === ORDER_STATUS.OUT_FOR_DELIVERY;
  }

  canCancel() {
    // Only allow cancellation in IN_PROGRESS state
    return this.orderStatus === ORDER_STATUS.IN_PROGRESS;
  }

  isTerminalState() {
    // Check if order is in a terminal state (no further actions available)
    return [
      ORDER_STATUS.COMPLETED,
      ORDER_STATUS.CANCELLED,
      ORDER_STATUS.REJECTED
    ].includes(this.orderStatus);
  }

  // Action methods
  getAvailableActions() {
    const actions = [];
    
    if (this.canAccept()) {
      actions.push({
        label: 'Accept Order',
        value: ORDER_STATUS.IN_PROGRESS,
        color: 'primary'
      });
    }

    if (this.canReject()) {
      actions.push({
        label: 'Reject Order',
        value: ORDER_STATUS.REJECTED,
        color: 'error',
        requiresReason: true
      });
    }

    if (this.canMarkOutForDelivery()) {
      actions.push({
        label: 'Out for Delivery',
        value: ORDER_STATUS.OUT_FOR_DELIVERY,
        color: 'info'
      });
    }

    if (this.canComplete()) {
      actions.push({
        label: 'Complete Order',
        value: ORDER_STATUS.COMPLETED,
        color: 'success'
      });
    }

    if (this.canCancel()) {
      actions.push({
        label: 'Cancel Order',
        value: ORDER_STATUS.CANCELLED,
        color: 'error'
      });
    }

    return actions;
  }

  // Helper methods
  getDeliveryTimeEstimate() {
    const now = Date.now();
    const orderTime = this.createdAt * 1000;
    const timeDiff = now - orderTime;
    const hoursElapsed = timeDiff / (1000 * 60 * 60);

    if (this.orderStatus === ORDER_STATUS.COMPLETED) {
      return 'Delivered';
    }

    if (this.orderStatus === ORDER_STATUS.CANCELLED) {
      return 'Cancelled';
    }

    if (hoursElapsed < 1) {
      return 'Within 1 hour';
    } else if (hoursElapsed < 2) {
      return '1-2 hours';
    } else {
      return '2+ hours';
    }
  }

  getPriorityLevel() {
    const now = Date.now();
    const orderTime = this.createdAt * 1000;
    const timeDiff = now - orderTime;
    const hoursElapsed = timeDiff / (1000 * 60 * 60);

    if (hoursElapsed > 2) return 'High';
    if (hoursElapsed > 1) return 'Medium';
    return 'Normal';
  }

  // Static methods
  static formatCurrency(amount) {
    // Handle undefined, null, or NaN
    if (amount === undefined || amount === null || isNaN(amount)) {
      return '₹0';
    }
    
    // Convert to number and handle decimals
    const numAmount = Number(amount);
    if (isNaN(numAmount)) {
      return '₹0';
    }

    try {
      return new Intl.NumberFormat('en-IN', {
        style: 'currency',
        currency: 'INR',
        minimumFractionDigits: 0,
        maximumFractionDigits: 0
      }).format(numAmount);
    } catch (error) {
      console.error('Error formatting currency:', error);
      return `₹${numAmount.toFixed(0)}`;
    }
  }

  static isValidOrderData(data) {
    try {
      new Order(data);
      return true;
    } catch (error) {
      console.error('Order validation failed:', error);
      return false;
    }
  }
}
