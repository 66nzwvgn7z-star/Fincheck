/// FinTrack - Role & Permission Management System
/// نظام الأدوار والصلاحيات

import 'package:flutter_riverpod/flutter_riverpod.dart';

// ============================================
// Role Enum
// ============================================

enum AppRole {
  superAdmin('super_admin', 'مدير النظام'),
  manager('manager', 'مدير'),
  accountant('accountant', 'محاسب'),
  user('user', 'مستخدم'),
  viewer('viewer', 'مشاهد');

  const AppRole(this.value, this.displayName);
  final String value;
  final String displayName;

  static AppRole fromString(String value) {
    return AppRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => AppRole.user,
    );
  }
}

// ============================================
// Permission Enum
// ============================================

enum Permission {
  // Transactions
  transactionsCreateOwn,
  transactionsReadOwn,
  transactionsReadAll,
  transactionsReadAssigned,
  transactionsUpdateOwn,
  transactionsUpdateAll,
  transactionsDeleteOwn,
  transactionsDeleteAll,

  // Accounts
  accountsCreateOwn,
  accountsReadOwn,
  accountsReadAll,
  accountsUpdateOwn,
  accountsUpdateAll,

  // Devices
  devicesRegisterOwn,
  devicesViewOwn,
  devicesViewAll,
  devicesManageAll,

  // Users
  usersInvite,
  usersAssignRole,
  usersRemove,

  // Reports
  reportsViewOwn,
  reportsViewAll,
  reportsExportAll,

  // Settings
  settingsManageOwn,
  settingsManageAll,
}

// ============================================
// Permission Matrix
// ============================================

class PermissionMatrix {
  /// Map of permissions per role
  static const Map<AppRole, Set<Permission>> _matrix = {
    AppRole.superAdmin: {
      ...Permission.values,
    },

    AppRole.manager: {
      Permission.transactionsCreateOwn,
      Permission.transactionsReadOwn,
      Permission.transactionsReadAll,
      Permission.transactionsUpdateOwn,
      Permission.transactionsUpdateAll,
      Permission.transactionsDeleteOwn,
      Permission.transactionsDeleteAll,
      Permission.accountsCreateOwn,
      Permission.accountsReadOwn,
      Permission.accountsReadAll,
      Permission.accountsUpdateOwn,
      Permission.accountsUpdateAll,
      Permission.devicesRegisterOwn,
      Permission.devicesViewOwn,
      Permission.devicesViewAll,
      Permission.devicesManageAll,
      Permission.usersInvite,
      Permission.usersAssignRole,
      Permission.usersRemove,
      Permission.reportsViewOwn,
      Permission.reportsViewAll,
      Permission.reportsExportAll,
      Permission.settingsManageOwn,
      Permission.settingsManageAll,
    },

    AppRole.accountant: {
      Permission.transactionsCreateOwn,
      Permission.transactionsReadOwn,
      Permission.transactionsReadAssigned,
      Permission.transactionsUpdateOwn,
      Permission.accountsCreateOwn,
      Permission.accountsReadOwn,
      Permission.devicesRegisterOwn,
      Permission.devicesViewOwn,
      Permission.reportsViewOwn,
      Permission.reportsViewAll,
      Permission.reportsExportAll,
      Permission.settingsManageOwn,
    },

    AppRole.user: {
      Permission.transactionsCreateOwn,
      Permission.transactionsReadOwn,
      Permission.transactionsUpdateOwn,
      Permission.transactionsDeleteOwn,
      Permission.accountsCreateOwn,
      Permission.accountsReadOwn,
      Permission.accountsUpdateOwn,
      Permission.devicesRegisterOwn,
      Permission.devicesViewOwn,
      Permission.reportsViewOwn,
      Permission.settingsManageOwn,
    },

    AppRole.viewer: {
      Permission.transactionsReadOwn,
      Permission.accountsReadOwn,
      Permission.devicesViewOwn,
      Permission.reportsViewOwn,
    },
  };

  /// Check if a role has a specific permission
  static bool hasPermission(AppRole role, Permission permission) {
    final permissions = _matrix[role];
    if (permissions == null) return false;
    return permissions.contains(permission);
  }

  /// Get all permissions for a role
  static Set<Permission> getPermissions(AppRole role) {
    return _matrix[role] ?? {};
  }

  /// Check if a role can perform action on target role
  static bool canManageRole(AppRole actorRole, AppRole targetRole) {
    // Super admin can manage everyone
    if (actorRole == AppRole.superAdmin) return true;

    // Manager can manage accountant, user, viewer
    if (actorRole == AppRole.manager) {
      return targetRole == AppRole.accountant ||
          targetRole == AppRole.user ||
          targetRole == AppRole.viewer;
    }

    // Cannot manage same or higher role
    return false;
  }
}

// ============================================
// User Profile Model
// ============================================

class UserProfile {
  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final String? avatarUrl;
  final AppRole role;
  final String? managerCode;
  final String? parentManagerId;
  final bool isActive;
  final DateTime createdAt;

  UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    this.avatarUrl,
    this.role = AppRole.user,
    this.managerCode,
    this.parentManagerId,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Check if user has a permission
  bool hasPermission(Permission permission) {
    return PermissionMatrix.hasPermission(role, permission);
  }

  /// Check if user is a manager
  bool get isManager =>
      role == AppRole.manager || role == AppRole.superAdmin;

  /// Check if user is assigned to a manager
  bool get hasManager => parentManagerId != null;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      phone: json['phone'],
      avatarUrl: json['avatar_url'],
      role: AppRole.fromString(json['role'] ?? 'user'),
      managerCode: json['manager_code'],
      parentManagerId: json['parent_manager_id'],
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'phone': phone,
        'avatar_url': avatarUrl,
        'role': role.value,
        'manager_code': managerCode,
        'parent_manager_id': parentManagerId,
        'is_active': isActive,
        'created_at': createdAt.toIso8601String(),
      };

  UserProfile copyWith({
    String? fullName,
    String? phone,
    String? avatarUrl,
    AppRole? role,
    String? managerCode,
    String? parentManagerId,
    bool? isActive,
  }) {
    return UserProfile(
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

// ============================================
// Manager Linking System
// ============================================

/// خدمة ربط المستخدمين بالمدير
class ManagerLinkingService {
  /// Generate a unique manager code
  static String generateManagerCode() {
    final random = DateTime.now().millisecondsSinceEpoch;
    final code = random.toRadixString(36).toUpperCase().substring(0, 6);
    return 'MGR-$code';
  }

  /// Validate manager code format
  static bool isValidManagerCode(String code) {
    return RegExp(r'^MGR-[A-Z0-9]{6}$').hasMatch(code);
  }
}

// ============================================
// Access Control Middleware
// ============================================

/// Middleware للتحقق من الصلاحيات قبل تنفيذ أي عملية
class AccessControl {
  /// Check if the current user can perform an action
  /// Throws [UnauthorizedException] if not permitted
  static void checkPermission(UserProfile user, Permission permission) {
    if (!user.hasPermission(permission)) {
      throw UnauthorizedException(
        'لا تملك صلاحية: ${permission.name}',
        requiredPermission: permission,
        currentRole: user.role,
      );
    }
  }

  /// Check if user can access another user's data
  static bool canAccessUserData(
    UserProfile currentUser,
    String targetUserId,
  ) {
    // Can always access own data
    if (currentUser.id == targetUserId) return true;

    // Super admin can access all
    if (currentUser.role == AppRole.superAdmin) return true;

    // Manager can access managed users' data
    if (currentUser.role == AppRole.manager) {
      return currentUser.hasPermission(Permission.transactionsReadAll);
    }

    // Accountant can access assigned data only
    if (currentUser.role == AppRole.accountant) {
      return currentUser.hasPermission(Permission.transactionsReadAssigned);
    }

    return false;
  }
}

// ============================================
// Exceptions
// ============================================

class UnauthorizedException implements Exception {
  final String message;
  final Permission? requiredPermission;
  final AppRole? currentRole;

  UnauthorizedException(
    this.message, {
    this.requiredPermission,
    this.currentRole,
  });

  @override
  String toString() => 'UnauthorizedException: $message';
}

// ============================================
// Riverpod Providers
// ============================================

/// Current user profile provider
final currentUserProvider = StateProvider<UserProfile?>((ref) => null);

/// Check if user is logged in
final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});

/// Check if user is a manager
final isManagerProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider)?.isManager ?? false;
});

/// Permission checker provider
final permissionCheckerProvider = Provider<PermissionChecker>((ref) {
  final user = ref.watch(currentUserProvider);
  return PermissionChecker(user);
});

class PermissionChecker {
  final UserProfile? _user;

  PermissionChecker(this._user);

  bool has(Permission permission) {
    if (_user == null) return false;
    return _user!.hasPermission(permission);
  }

  bool get canViewAllTransactions =>
      has(Permission.transactionsReadAll) ||
      has(Permission.transactionsReadAssigned);

  bool get canManageUsers =>
      has(Permission.usersInvite) ||
      has(Permission.usersAssignRole) ||
      has(Permission.usersRemove);

  bool get canExportReports => has(Permission.reportsExportAll);

  bool get canManageDevices => has(Permission.devicesManageAll);
}

// ============================================
// Role-based UI Visibility Widget
// ============================================

/// Widget that shows/hides content based on permissions
/// 
/// Usage:
/// ```dart
/// PermissionGate(
///   permission: Permission.transactionsReadAll,
///   child: ManagerDashboardButton(),
/// )
/// ```
class PermissionGate {
  final Permission permission;
  final UserProfile? user;

  PermissionGate({required this.permission, required this.user});

  bool get canSee => user?.hasPermission(permission) ?? false;
}
