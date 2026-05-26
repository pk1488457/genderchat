class User {
  final String id;
  final String name;
  final String email;
  final String gender;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.gender,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['_id'] ?? json['id']).toString(), // Ensure string
      name: json['name'].toString(),
      email: json['email'].toString(),
      gender: json['gender'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'gender': gender,
    };
  }
}