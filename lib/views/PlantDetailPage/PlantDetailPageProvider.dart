import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlantDetailPageProvider extends GetConnect {
  final SharedPreferencesAsync prefs;

  PlantDetailPageProvider({required this.prefs});

  Future<int?> addToWishlist(int plantId) async {
    final apiUrl = dotenv.env['API_URL'];
    final jwtToken = await prefs.getString('authToken');

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    if (jwtToken == null) {
      throw Exception('JWT token is not found in SharedPreferences');
    }

    final response = await post(
      '$apiUrl/wishlist',
      {'plantId': plantId},
      headers: {'Authorization': 'Bearer $jwtToken'},
    );

    return response.statusCode;
  }
}
