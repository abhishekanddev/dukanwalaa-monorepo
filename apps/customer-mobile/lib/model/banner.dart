import 'dart:convert';

class Banner {
  String? id;
  String? vendorId;
  String? name;
  String? imageUrl;
  String?
      actionType; // IMAGE, URL, VENDOR, PRODUCT, CATEGORY, SEARCH, OFFER, etc.
  String? actionValue; // ID, URL, search keyword, etc.
  bool? isActive; // Active status of the banner
  DateTime? startDate; // Start date for scheduled display
  DateTime? endDate; // End date for scheduled display
  int? priority; // Determines banner order
  Map<String, dynamic>? metadata; // Extra dynamic data

  Banner({
    this.id,
    this.vendorId,
    this.name,
    this.imageUrl,
    this.actionType,
    this.actionValue,
    this.isActive,
    this.startDate,
    this.endDate,
    this.priority,
    this.metadata,
  });

  /// Factory constructor to create a `BannerModel` from JSON
  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: json['id'],
      vendorId: json['vendorId'],
      name: json['name'],
      imageUrl: json['imageUrl'],
      actionType: json['type'],
      actionValue: json['data'],
      isActive: json['isActive'] ?? true,
      startDate:
          json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      priority: json['priority'] ?? 0,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
    );
  }

  /// Converts `BannerModel` to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vendorId': vendorId,
      'name': name,
      'imageUrl': imageUrl,
      'type': actionType,
      'data': actionValue,
      'isActive': isActive,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'priority': priority,
      'metadata': metadata,
    };
  }

  /// Converts a JSON string to a `BannerModel` object
  static Banner fromJsonString(String jsonString) {
    return Banner.fromJson(json.decode(jsonString));
  }

  /// Converts the `BannerModel` object to a JSON string
  String toJsonString() {
    return json.encode(toJson());
  }
}
