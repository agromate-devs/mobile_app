import 'package:flutter/foundation.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../models/app_caches.dart';
import 'login_utils.dart';

class PlantImageRepository {
  static Future<Uint8List?> fetchImageWithAuth(String image) async {
    try {
      final apiUrl = dotenv.env['API_URL'];
      final sessionToken = getToken();

      final response = await http.get(
        Uri.parse('$apiUrl/plants/$image'),
        headers: {'Authorization': 'Bearer $sessionToken'},
      );
      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
      return null;
    } catch (e) {
      debugPrint('fetchImageWithAuth failed: $e');
      return null;
    }
  }

  static Future<Uint8List?> fetchCachedImageWithAuth(String image) {
    return GetIt.instance<PlantImageCache>().get(image);
  }
}
