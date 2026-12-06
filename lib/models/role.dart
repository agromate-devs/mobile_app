import 'user_permissions/user_permissions.dart';

/// Role as returned by GET /role (administration section).
class Role {
  final String name;
  final String? description;
  final Set<Permission> permissions;
  final int userCount;

  // Admin and default roles: they can't be renamed or deleted, and the
  // permissions of the admin role can't be changed
  final bool isProtected;

  Role({
    required this.name,
    required this.description,
    required this.permissions,
    required this.userCount,
    required this.isProtected,
  });

  bool get isAdmin => name == adminRole;

  static Role fromJson(Map<String, dynamic> json) {
    return Role(
      name: json['name'],
      description: json['description'],
      permissions: Permission.fromValues(json['permissions']),
      userCount: json['userCount'],
      isProtected: json['protected'],
    );
  }
}
