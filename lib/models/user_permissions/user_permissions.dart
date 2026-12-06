import 'package:mobx/mobx.dart';

part 'user_permissions.g.dart';

/// Permissions checked by the backend (Prisma enum `Permission` of the server).
/// [value] is the name used by the API.
enum Permission {
  plantCreate('PLANT_CREATE'),
  plantRead('PLANT_READ'),
  plantUpdate('PLANT_UPDATE'),
  plantDelete('PLANT_DELETE'),
  agrosmartCreate('AGROSMART_CREATE'),
  agrosmartRead('AGROSMART_READ'),
  agrosmartUpdate('AGROSMART_UPDATE'),
  agrosmartDelete('AGROSMART_DELETE'),
  agrosmartControl('AGROSMART_CONTROL'),
  agrosmartMetricsRead('AGROSMART_METRICS_READ'),
  webcamCreate('WEBCAM_CREATE'),
  webcamRead('WEBCAM_READ'),
  webcamUpdate('WEBCAM_UPDATE'),
  webcamDelete('WEBCAM_DELETE'),
  webcamStream('WEBCAM_STREAM'),
  wishlistCreate('WISHLIST_CREATE'),
  wishlistRead('WISHLIST_READ'),
  wishlistDelete('WISHLIST_DELETE'),
  userRead('USER_READ'),
  userUpdate('USER_UPDATE'),
  userDelete('USER_DELETE'),
  fcmInstallationCreate('FCM_INSTALLATION_CREATE'),
  fcmInstallationDelete('FCM_INSTALLATION_DELETE'),
  telemetryCreate('TELEMETRY_CREATE'),
  roleManage('ROLE_MANAGE');

  const Permission(this.value);

  final String value;

  static final Map<String, Permission> _byValue = {
    for (final permission in Permission.values) permission.value: permission,
  };

  /// Converts the API names, skipping the ones this version of the app
  /// doesn't know (permissions added later on the server).
  static Set<Permission> fromValues(Iterable<dynamic> values) => {
    for (final value in values) ?_byValue[value],
  };
}

// Permissions of the current session, shared through GetIt so every widget
// using them is updated when they change. They only decide what the UI shows:
// the backend still checks every request and answers 403
class UserPermissions = _UserPermissions with _$UserPermissions;

abstract class _UserPermissions with Store {
  @observable
  ObservableSet<Permission> _permissions = ObservableSet<Permission>();

  // False until the permissions are loaded from the cache or the backend
  @observable
  bool _loaded = false;

  bool get loaded => _loaded;

  Set<Permission> get permissions => _permissions;

  bool can(Permission permission) => _permissions.contains(permission);

  @action
  void setPermissions(Iterable<Permission> permissions) {
    _permissions = ObservableSet<Permission>.of(permissions);
    _loaded = true;
  }

  @action
  void clear() {
    _permissions = ObservableSet<Permission>();
    _loaded = false;
  }
}
