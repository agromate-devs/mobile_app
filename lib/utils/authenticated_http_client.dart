import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:synchronized/synchronized.dart';

import '../models/user_permissions/user_permissions_repository.dart';
import '../models/user_permissions/user_permissions_utils.dart';
import 'dialog_utils.dart';
import 'login_utils.dart';

/// HTTP client that logs out the current user when the API rejects the
/// session with an unauthorized response, and shows an alert and refreshes the
/// permissions when it rejects a request with a forbidden response.
class AuthenticatedHttpClient extends http.BaseClient {
  AuthenticatedHttpClient({
    http.Client? innerClient,
    String forbiddenMessage = "You don't have permission for this operation",
  }) : _innerClient = innerClient ?? http.Client(),
       _forbiddenMessage = forbiddenMessage;

  final http.Client _innerClient;

  // Shown on a 403: repositories whose 403 means something more specific than
  // a missing permission create their own client with a custom message
  final String _forbiddenMessage;

  // Static: shared by every client, so a session expired or a 403 received
  // by several repositories together is handled once
  static final _isLoggingOut = Lock();
  static final _isRefreshingPermissions = Lock();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _innerClient.send(request);

    if (response.statusCode == 401) {
      await _isLoggingOut.synchronized(() async {
        await _logout();
      });
    }

    if (response.statusCode == 403 &&
        !request.url.path.endsWith(UserPermissionsRepository.path)) {
      // Awaited: the caller handles the response after the user closed the
      // alert, so it can e.g. leave the page without closing the alert instead
      await _onForbidden();
    }

    return response;
  }

  // The permissions may have changed on the server since they were downloaded:
  // tell the user and refresh them, so the UI hides what can't be done anymore
  Future<void> _onForbidden() async {
    // Several rejected requests together need a single alert and refresh
    if (_isRefreshingPermissions.locked) return;
    await _isRefreshingPermissions.synchronized(() async {
      final context = navigatorKey.currentContext;
      if (context != null && context.mounted) {
        await showAlert(
          context,
          title: "Permission denied",
          message: _forbiddenMessage,
        );
      }
      await fetchUserPermissions();
    });
  }

  Future<void> _logout() async {
    final navigator = navigatorKey.currentState;
    final context = navigator?.context;
    final getIt = GetIt.instance;
    if (context == null ||
        !context.mounted ||
        !getIt.isRegistered<FlutterSecureStorage>()) {
      return;
    }

    await logoutFromAccount(context, getIt<FlutterSecureStorage>());
  }

  @override
  void close() {
    _innerClient.close();
  }
}
