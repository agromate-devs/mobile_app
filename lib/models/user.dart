import 'user_permissions/user_permissions.dart';

/// User as returned by GET /users, with its roles and direct permissions.
class User {
  final String username;
  final String email;
  final List<String> roles;

  // Granted directly to the user, on top of those of the roles
  final Set<Permission> directPermissions;

  User({
    required this.username,
    required this.email,
    required this.roles,
    required this.directPermissions,
  });

  User copyWith({List<String>? roles, Set<Permission>? directPermissions}) {
    return User(
      username: username,
      email: email,
      roles: roles ?? this.roles,
      directPermissions: directPermissions ?? this.directPermissions,
    );
  }

  static User fromJson(Map<String, dynamic> json) {
    return User(
      username: json['username'],
      email: json['email'],
      roles: (json['roles'] as List<dynamic>).cast<String>(),
      directPermissions: Permission.fromValues(json['permissions']),
    );
  }
}
