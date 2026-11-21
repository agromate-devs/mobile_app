import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:synchronized/synchronized.dart';

import 'login_utils.dart';

/// Shared HTTP client that logs out the current user when the API rejects the
/// session with an unauthorized response.
class AuthenticatedHttpClient extends http.BaseClient {
  AuthenticatedHttpClient({http.Client? innerClient})
    : _innerClient = innerClient ?? http.Client();

  final http.Client _innerClient;
  final _isLoggingOut = Lock();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _innerClient.send(request);

    if (response.statusCode == 401) {
      await _isLoggingOut.synchronized(() async {
        await _logout();
      });
    }

    return response;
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
