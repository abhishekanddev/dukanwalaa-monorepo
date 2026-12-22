class Banner {
  String? id;
  String? vendorId;
  String? name;
  String? imageUrl;
  int? createdAt;
  int? updatedAt;

  Banner(
      {this.id,
      this.vendorId,
      this.name,
      this.imageUrl,
      this.createdAt,
      this.updatedAt});

  Banner.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    vendorId = json['vendorId'];
    name = json['name'];
    imageUrl = json['imageUrl'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['vendorId'] = vendorId;
    data['name'] = name;
    data['imageUrl'] = imageUrl;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
