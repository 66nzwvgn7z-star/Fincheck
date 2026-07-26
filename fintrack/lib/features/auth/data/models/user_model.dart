// FinTrack - User Model
import 'package:supabase_flutter/supabase_flutter.dart';

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final String? avatarUrl;
  final String role;
  final String? managerCode;
  final String? parentManagerId;
  final bool isActive;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    this.avatarUrl,
    this.role = 'user',
    this.managerCode,
    this.parentManagerId,
    this.isActive = true,
    required this.createdAt,
  });

  bool get isManager => role == 'manager' || role == 'super_admin';
  bool get hasManager => parentManagerId != null;

  factory UserModel.fromSupabaseUser(User user) {
    return UserModel(
      id: user.id,
      email: user.email ?? '',
      fullName: user.userMetadata?['full_name'] ?? '',
      phone: user.userMetadata?['phone'],
      role: user.userMetadata?['role'] ?? 'user',
      createdAt: DateTime.parse(user.createdAt),
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      phone: json['phone'],
      avatarUrl: json['avatar_url'],
      role: json['role'] ?? 'user',
      managerCode: json['manager_code'],
      parentManagerId: json['parent_manager_id'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'phone': phone,
        'avatar_url': avatarUrl,
        'role': role,
        'manager_code': managerCode,
        'parent_manager_id': parentManagerId,
        'is_active': isActive,
        'created_at': createdAt.toIso8601String(),
      };

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? avatarUrl,
    String? role,
    String? managerCode,
    String? parentManagerId,
    bool? isActive,
  }) {
    return UserModel(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      managerCode: managerCode ?? this.managerCode,
      parentManagerId: parentManagerId ?? this.parentManagerId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
