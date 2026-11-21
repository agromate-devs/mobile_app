import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils.dart';
import '../../utils/base_repository.dart';

class PlantDetailRepository extends BaseRepository {
  Future<int?> addToWishlist(int plantId) async {
    final apiUrl = dotenv.env['API_URL'];
    final jwtToken = getToken();

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    try {
      final response = await httpClient.post(
        Uri.parse('$apiUrl/wishlist'),
        body: {'plantId': plantId.toString()},
        headers: {'Authorization': 'Bearer $jwtToken'},
      );

      return response.statusCode;
    } catch (e) {
      debugPrint('addToWishlist failed: $e');
      return null;
    }
  }
}
