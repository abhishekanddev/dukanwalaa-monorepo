class Customer {
  String? id;
  String? firstName;
  String? lastName;
  String? displayName;
  String? mobile;
  String? email;
  int? createdAt;
  String? status;
  String? token;
  String? address;
  int? updatedAt;

  Customer(
      {this.id,
      this.firstName,
      this.lastName,
      this.displayName,
      this.mobile,
      this.email,
      this.createdAt,
      this.status,
      this.token,
      this.updatedAt,
      this.address});

  Customer.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    displayName = json['displayName'];
    mobile = json['mobile'];
    email = json['email'];

    createdAt = json['createdAt'];

    status = json['status'];
    token = json['token'];
    address = json['address'];

    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['displayName'] = displayName;
    data['mobile'] = mobile;
    data['email'] = email;

    data['createdAt'] = createdAt;

    data['status'] = status;
    data['token'] = token;
    data['address'] = address;

    data['updatedAt'] = updatedAt;

    return data;
  }

  Customer copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? displayName,
    String? mobile,
    String? email,
    String? dob,
    String? gender,
    String? avtar,
    String? status,
    String? token,
    String? address,
    int? createdAt,
    int? updatedAt,
  }) {
    return Customer(
        id: id ?? this.id,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        displayName: displayName ?? this.displayName,
        mobile: mobile ?? this.mobile,
        email: email ?? this.email,
        address: address ?? this.address,
        token: token ?? this.token,
        status: status ?? this.status,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
        createdAt: createdAt ?? createdAt);
  }
}
