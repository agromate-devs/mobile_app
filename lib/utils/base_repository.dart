import 'package:agromate/utils/authenticated_http_client.dart';
import 'package:http/http.dart' as http;

/// Base class for repositories so every API request uses the shared
/// authentication response hook.
abstract class BaseRepository {
  static final http.Client _client = AuthenticatedHttpClient();

  http.Client get httpClient => _client;
}
