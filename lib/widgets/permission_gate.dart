import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';

import '../models/user_permissions/user_permissions.dart';

/// Shows [child] only if the logged user has [permission], otherwise
/// [fallback] (nothing by default). Rebuilds when the permissions change.
class PermissionGate extends StatelessWidget {
  final Permission permission;
  final Widget child;
  final Widget? fallback;

  const PermissionGate({
    super.key,
    required this.permission,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) => GetIt.instance<UserPermissions>().can(permission)
          ? child
          : fallback ?? const SizedBox.shrink(),
    );
  }
}
