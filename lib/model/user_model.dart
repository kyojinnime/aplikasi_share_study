class UserModel {
  final int? userId;
  final String username;
  final String email;
  final String fullname;
  final String role;
  final String? profilePicture;
  final String status;
  final String? createdAt;
  final String? updatedAt;

  UserModel({
    this.userId,
    required this.username,
    required this.email,
    required this.fullname,
    required this.role,
    this.profilePicture,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    if (userId != null) 'user_id': userId.toString(),
    'username': username,
    'email': email,
    'fullname': fullname,
    'role': role,
    if (profilePicture != null) 'profile_picture': profilePicture,
    'status': status,
    if (createdAt != null) 'created_at': createdAt,
    if (updatedAt != null) 'updated_at': updatedAt,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'] != null ? int.parse(json['user_id'].toString()) : null,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      fullname: json['fullname'] ?? '',
      role: json['role'] ?? 'user',
      profilePicture: json['profile_picture'],
      status: json['status'] ?? 'active',
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}