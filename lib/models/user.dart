class User {
  int? id;
  String email;
  String password;
  String role;

  User({
    this.id,
    required this.email,
    required this.password,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['user_id'] ?? json['id'],
      email: json['email'] ?? '',
      password: '', // Ne pas récupérer le mot de passe depuis le JSON
      role: json['role'] ?? 'client',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'role': role,
    };
  }
}

class Client extends User {
  String firstName;
  String lastName;
  String phone;
  String cin;
  String? dateOfBirth;
  String? address;

  Client({
    required String email,
    required String password,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.cin,
    this.dateOfBirth,
    this.address,
    int? id,
  }) : super(
    id: id,
    email: email,
    password: password,
    role: 'client',
  );

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['user_id'] ?? json['id'],
      email: json['email'] ?? '',
      password: '', // Ne pas récupérer le mot de passe
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      phone: json['phone'] ?? '',
      cin: json['cin'] ?? '',
      dateOfBirth: json['date_of_birth'],
      address: json['address'],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = super.toJson();
    json.addAll({
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'cin': cin,
      'date_of_birth': dateOfBirth,
      'address': address,
    });
    return json;
  }

  String get fullName => '$firstName $lastName';
}

class Admin extends User {
  String firstName;
  String lastName;
  String phone;
  int? companyId;
  String? position;

  Admin({
    required String email,
    required String password,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.companyId,
    this.position,
    int? id,
  }) : super(
    id: id,
    email: email,
    password: password,
    role: 'admin',
  );

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      id: json['user_id'] ?? json['id'],
      email: json['email'] ?? '',
      password: '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      phone: json['phone'] ?? '',
      companyId: json['company_id'],
      position: json['position'],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = super.toJson();
    json.addAll({
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'company_id': companyId,
      'position': position,
    });
    return json;
  }

  String get fullName => '$firstName $lastName';
}

class AdminRegisterData extends User {
  // Informations personnelles
  String firstName;
  String lastName;
  String? adminPhone;
  String? position;

  // Informations de la compagnie
  String companyName;
  String rcNumber;
  String? taxId;
  String phone;
  String address;
  String? companyEmail;
  String? website;
  String? description;

  AdminRegisterData({
    required String email,
    required String password,
    required this.firstName,
    required this.lastName,
    required this.companyName,
    required this.rcNumber,
    required this.phone,
    required this.address,
    this.adminPhone,
    this.position,
    this.taxId,
    this.companyEmail,
    this.website,
    this.description,
  }) : super(email: email, password: password, role: 'admin');

  @override
  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = super.toJson();
    json.addAll({
      'first_name': firstName,
      'last_name': lastName,
      'admin_phone': adminPhone,
      'position': position,
      'company_name': companyName,
      'rc_number': rcNumber,
      'tax_id': taxId,
      'phone': phone,
      'address': address,
      'company_email': companyEmail,
      'website': website,
      'description': description,
    });
    return json;
  }
}