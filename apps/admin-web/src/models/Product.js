export class Product {
  constructor(data = {}) {
    this.id = data.id || '';
    this.vendorId = data.vendorId || '';
    this.sku = data.sku || '';
    this.name = data.name || '';
    this.description = data.description || '';
    this.keyFeature = data.keyFeature || '';
    this.brand = data.brand || '';
    this.categoryIds = data.categoryIds || [];
    this.categoryNames = data.categoryNames || [];
    this.price = data.price || '';
    this.discountPrice = data.discountPrice || '';
    this.stock = data.stock || 0;
    this.images = data.images || [];
    this.mainImageUrl = data.mainImageUrl || '';
    this.unit = data.unit || '';
    this.ingredients = data.ingredients || '';
    this.shelfLife = data.shelfLife || '';
    this.taxRate = data.taxRate || 0;
    this.returnPolicy = data.returnPolicy || '';
    this.rating = data.rating || 0;
    this.isActive = data.isActive !== undefined ? data.isActive : true;
    this.relatedProducts = data.relatedProducts || [];
    this.countryOfOrigin = data.countryOfOrigin || '';
    this.bulkDiscounts = data.bulkDiscounts || [];
    this.loyaltyPricing = data.loyaltyPricing || [];
    this.couponCodes = data.couponCodes || [];
    this.productType = data.productType || '';
    this.dimensions = data.dimensions || '';
    this.warranty = data.warranty || '';
    this.reviews = data.reviews || 0;
    this.createdAt = data.createdAt || 0;
    this.updatedAt = data.updatedAt || 0;
    this.servingSizeInfo = data.servingSizeInfo || [];
  }

  static createEmpty() {
    return new Product();
  }

  static fromJSON(json) {
    return new Product(json);
  }

  toJSON() {
    return {
      id: this.id,
      vendorId: this.vendorId,
      sku: this.sku,
      name: this.name,
      description: this.description,
      keyFeature: this.keyFeature,
      brand: this.brand,
      categoryIds: this.categoryIds,
      categoryNames: this.categoryNames,
      price: this.price,
      discountPrice: this.discountPrice,
      stock: this.stock,
      images: this.images,
      mainImageUrl: this.mainImageUrl,
      unit: this.unit,
      ingredients: this.ingredients,
      shelfLife: this.shelfLife,
      taxRate: this.taxRate,
      returnPolicy: this.returnPolicy,
      rating: this.rating,
      isActive: this.isActive,
      relatedProducts: this.relatedProducts,
      countryOfOrigin: this.countryOfOrigin,
      bulkDiscounts: this.bulkDiscounts,
      loyaltyPricing: this.loyaltyPricing,
      couponCodes: this.couponCodes,
      productType: this.productType,
      dimensions: this.dimensions,
      warranty: this.warranty,
      reviews: this.reviews,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      servingSizeInfo: this.servingSizeInfo
    };
  }
}

export class BulkDiscount {
  constructor(data = {}) {
    this.minQuantity = data.minQuantity || 0;
    this.discountPercentage = data.discountPercentage || 0;
  }
}

export class LoyaltyPricing {
  constructor(data = {}) {
    this.loyaltyLevel = data.loyaltyLevel || '';
    this.discountPercentage = data.discountPercentage || 0;
    this.price = data.price || 0;
  }
}

export class NutritionalInfo {
  constructor(data = {}) {
    this.energy = data.energy || '';
    this.protein = data.protein || '';
    this.carbohydrate = data.carbohydrate || '';
    this.sugar = data.sugar || '';
    this.totalFat = data.totalFat || '';
    this.saturatedFat = data.saturatedFat || '';
    this.transFat = data.transFat || '';
    this.dietaryFiber = data.dietaryFiber || '';
    this.sodium = data.sodium || '';
    this.potassium = data.potassium || '';
    this.calcium = data.calcium || '';
    this.iron = data.iron || '';
    this.magnesium = data.magnesium || '';
  }
}

export class ServingSizeInfo {
  constructor(data = {}) {
    this.servingSize = data.servingSize || '';
    this.nutritionalValue = new NutritionalInfo(data.nutritionalValue);
  }
}
