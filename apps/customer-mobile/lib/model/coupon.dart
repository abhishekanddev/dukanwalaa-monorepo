class Coupon {
  final String id;
  final String vendorId;
  final String code;
  String? description;
  final String discountType; // 'fixed' or 'percentage'
  final num discountValue; // Amount or percentage value
  String? rewardProductId;
  final bool isActive;
  final double minCartValue;
  final double maxDiscount;
  double discountAmount;
  String? rewardProductName;
  String? rewardProductImage;


  Coupon({
    required this.id,
    required this.vendorId,
    required this.code,
    this.description,
    required this.discountType,
    this.rewardProductId,
    required this.isActive,
    required this.discountAmount,
    this.minCartValue = 0.0,
    this.maxDiscount = 0.0,
    this.discountValue = 0.0,
    this.rewardProductName,
    this.rewardProductImage,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'] ?? '',
      vendorId: json['vendorId'] ?? '',
      code: json['code'] ?? '',
      description: json['description'] ?? '',
      discountType: json['discountType'] ?? '',
      rewardProductId: json['rewardProductId'],
      isActive: json['isActive'] ?? false,
      discountAmount: (json['discountAmount'] ?? 0).toDouble(),
      minCartValue: (json['minCartValue'] ?? 0).toDouble(),
      maxDiscount: (json['maxDiscount'] ?? 0).toDouble(),
      discountValue: (json['discountValue'] ?? 0).toDouble(),
      rewardProductName: json['rewardProductName'],
      rewardProductImage: json['rewardProductImage'],

    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vendorId': vendorId,
      'code': code,
      'description': description,
      'discountType': discountType,
      'rewardProductId': rewardProductId,
      'isActive': isActive,
      'discountAmount': discountAmount,
      'minCartValue': minCartValue,
      'maxDiscount': maxDiscount,
      'discountValue': discountValue,
      'rewardProductName': rewardProductName,
      'rewardProductImage': rewardProductImage,
    };
  }
}
