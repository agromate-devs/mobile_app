import 'package:get_it/get_it.dart';

import 'user_permissions.dart';
import 'user_permissions_repository.dart';

final _repo = UserPermissionsRepository();

// Download the latest permissions from the backend. On failure the current
// ones are kept
Future<void> fetchUserPermissions() async {
  final values = await _repo.getPermissions();
  if (values == null) return;
  GetIt.instance<UserPermissions>().setPermissions(
    Permission.fromValues(values),
  );
}

void clearUserPermissions() {
  GetIt.instance<UserPermissions>().clear();
}

// For the checks outside the widgets (view models, utils). Inside an Observer
// the result is still tracked
bool hasPermission(Permission permission) =>
    GetIt.instance<UserPermissions>().can(permission);
