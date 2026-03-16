import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils.dart';
import '../models/Plant.dart';

class WishlistProvider extends GetConnect {
  Future<int?> addToWishlist(int plantId) async {
    final apiUrl = dotenv.env['API_URL'];
    final prefs = Get.find<SharedPreferencesAsync>();
    final jwtToken = await prefs.getString("authToken");

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    if (jwtToken == null) {
      showMessageDialog(
        "Authentication Error",
        "Please login to add plants to your wishlist.",
      );
      throw Exception("JWT token is not found in SharedPreferences");
    }

    final response = await post(
      '$apiUrl/wishlist',
      {"plantId": plantId},
      headers: {"Authorization": "Bearer $jwtToken"},
    );

    return response.statusCode;
  }
}

class PlantDetailPage extends StatelessWidget {
  final Plant plant;

  //  final List<String> tags;
  final WishlistProvider wishlistProvider = WishlistProvider();

  PlantDetailPage({
    super.key,
    required this.plant,
    //  this.tags = const ['VEGETABLES', 'HEALTHY'],
  });

  Future<void> addToWishlist(int plantId) async {
    final result = await wishlistProvider.addToWishlist(plantId);
    if (result == null) {
      showMessageDialog(
        "Error",
        "Failed to add plant to wishlist. Please try again.",
      );
      return;
    }

    if (result == 409) {
      showMessageDialog("Failed", "Plant already in wishlist.");
    } else if (result == 200) {
      showMessageDialog("Success", "Plant added to wishlist successfully.");
    } else {
      showMessageDialog(
        "Error",
        "Failed to add plant to wishlist. Please try again.",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final apiUrl = dotenv.env['API_URL'];

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: 400,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage("$apiUrl/plants/${plant.image}"),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  left: 16,
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back, color: Colors.black),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  right: 20,
                  child: FloatingActionButton(
                    onPressed: () async {
                      await addToWishlist(plant.id);
                    },
                    backgroundColor: const Color(0xFFE74C3C),
                    child: const Icon(Icons.favorite, color: Colors.white),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
              child: Text(
                "Image Copyright: ${plant.imageCopyright}",
                style: TextStyle(fontSize: 12, color: Colors.grey[800]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tags
                  /*   Wrap(
                    spacing: 12,
                    children: tags
                        .map(
                          (tag) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                color: Colors.blue[500],
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20), */
                  Text(
                    plant.name,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    plant.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildCharacteristicsSection(plant),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2ECC71),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Buy sems',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2ECC71),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Plant',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCharacteristicsSection(Plant characteristics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Characteristics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        _buildCharacteristicCard(
          icon: Icons.thermostat,
          label: 'Temperature',
          value:
              '${characteristics.temperatureMin}°C - ${characteristics.temperatureMax}°C',
        ),
        const SizedBox(height: 12),
        _buildCharacteristicCard(
          icon: Icons.opacity,
          label: 'Humidity',
          value: '${characteristics.humidity}%',
        ),
        const SizedBox(height: 12),
        _buildCharacteristicCard(
          icon: Icons.light_mode,
          label: 'Tipo di luce',
          value: characteristics.lightColor,
        ),
      ],
    );
  }

  Widget _buildCharacteristicCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: plant.plantColor, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
