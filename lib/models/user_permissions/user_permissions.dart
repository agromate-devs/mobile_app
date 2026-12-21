import 'package:mobx/mobx.dart';

part 'user_permissions.g.dart';

/// Resource a [Permission] refers to, used to group the permissions in the
/// administration pages. The order is the one shown to the user.
enum PermissionGroup {
  plants('Plants'),
  agrosmart('Agrosmart'),
  webcam('Webcam'),
  wishlist('Wishlist'),
  user('User'),
  notifications('Notifications'),
  telemetry('Telemetry');

  const PermissionGroup(this.label);

  final String label;

  /// Permissions of this group, in declaration order.
  List<Permission> get permissions => Permission.values
      .where((permission) => permission.group == this)
      .toList();
}

/// Permissions checked by the backend (Prisma enum `Permission` of the server).
/// [value] is the name used by the API, [label] the operation shown to the
/// user inside its [group].
enum Permission {
  plantCreate('PLANT_CREATE', PermissionGroup.plants, 'Create'),
  plantRead('PLANT_READ', PermissionGroup.plants, 'Read'),
  plantUpdate('PLANT_UPDATE', PermissionGroup.plants, 'Update'),
  plantDelete('PLANT_DELETE', PermissionGroup.plants, 'Delete'),
  agrosmartCreate('AGROSMART_CREATE', PermissionGroup.agrosmart, 'Create'),
  agrosmartRead('AGROSMART_READ', PermissionGroup.agrosmart, 'Read'),
  agrosmartUpdate('AGROSMART_UPDATE', PermissionGroup.agrosmart, 'Update'),
  agrosmartDelete('AGROSMART_DELETE', PermissionGroup.agrosmart, 'Delete'),
  agrosmartControl('AGROSMART_CONTROL', PermissionGroup.agrosmart, 'Control'),
  agrosmartMetricsRead(
    'AGROSMART_METRICS_READ',
    PermissionGroup.agrosmart,
    'Read metrics',
  ),
  webcamCreate('WEBCAM_CREATE', PermissionGroup.webcam, 'Create'),
  webcamRead('WEBCAM_READ', PermissionGroup.webcam, 'Read'),
  webcamUpdate('WEBCAM_UPDATE', PermissionGroup.webcam, 'Update'),
  webcamDelete('WEBCAM_DELETE', PermissionGroup.webcam, 'Delete'),
  webcamStream('WEBCAM_STREAM', PermissionGroup.webcam, 'Watch stream'),
  wishlistCreate('WISHLIST_CREATE', PermissionGroup.wishlist, 'Create'),
  wishlistRead('WISHLIST_READ', PermissionGroup.wishlist, 'Read'),
  wishlistDelete('WISHLIST_DELETE', PermissionGroup.wishlist, 'Delete'),
  userRead('USER_READ', PermissionGroup.user, 'Read'),
  userUpdate('USER_UPDATE', PermissionGroup.user, 'Update'),
  userDelete('USER_DELETE', PermissionGroup.user, 'Delete'),
  fcmInstallationCreate(
    'FCM_INSTALLATION_CREATE',
    PermissionGroup.notifications,
    'Register device',
  ),
  fcmInstallationDelete(
    'FCM_INSTALLATION_DELETE',
    PermissionGroup.notifications,
    'Unregister device',
  ),
  telemetryCreate('TELEMETRY_CREATE', PermissionGroup.telemetry, 'Send');

  const Permission(this.value, this.group, this.label);

  final String value;
  final PermissionGroup group;
  final String label;

  static final Map<String, Permission> _byValue = {
    for (final permission in Permission.values) permission.value: permission,
  };

  /// Converts the API names, skipping the ones this version of the app
  /// doesn't know (permissions added later on the server).
  static Set<Permission> fromValues(Iterable<dynamic> values) => {
    for (final value in values) ?_byValue[value],
  };
}

/// Role that can use the administration endpoints. They have no permission:
/// the server checks this role, so the app reads it from the user's roles.
const adminRole = 'admin';

// Permissions and roles of the current session, shared through GetIt so every
// widget using them is updated when they change. They only decide what the UI
// shows: the backend still checks every request and answers 403
class UserPermissions = _UserPermissions with _$UserPermissions;

abstract class _UserPermissions with Store {
  @observable
  ObservableSet<Permission> _permissions = ObservableSet<Permission>();

  // Only used to know if the user is an admin: the UI checks the permissions
  @observable
  ObservableSet<String> _roles = ObservableSet<String>();

  // False until the permissions are downloaded from the backend
  @observable
  bool _loaded = false;

  bool get loaded => _loaded;

  Set<Permission> get permissions => _permissions;

  bool get isAdmin => _roles.contains(adminRole);

  bool can(Permission permission) => _permissions.contains(permission);

  @action
  void setPermissions(
    Iterable<Permission> permissions,
    Iterable<String> roles,
  ) {
    _permissions = ObservableSet<Permission>.of(permissions);
    _roles = ObservableSet<String>.of(roles);
    _loaded = true;
  }

  @action
  void clear() {
    _permissions = ObservableSet<Permission>();
    _roles = ObservableSet<String>();
    _loaded = false;
  }
}
