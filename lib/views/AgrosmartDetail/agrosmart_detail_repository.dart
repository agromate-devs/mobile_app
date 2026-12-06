import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../models/owned_agrosmart.dart';
import '../../utils.dart';
import '../../utils/authenticated_http_client.dart';
import '../../utils/base_repository.dart';

class AgrosmartDetailRepository extends BaseRepository {
  // Its requests are about a single agrosmart: a 403 means that it isn't
  // associated with the user anymore
  @override
  final httpClient = AuthenticatedHttpClient(
    forbiddenMessage: agrosmartNotOwnedMessage,
  );

  Future<List<dynamic>?> getAgrosmartMetrics(String agrosmartId) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    try {
      final sessionToken = getToken();
      final response = await httpClient.get(
        Uri.parse('$apiUrl/agrosmart_mean_metrics').replace(
          queryParameters: {
            "id": agrosmartId,
            "interval": "24",
            "time_window": "4",
          },
        ),
        headers: {'Authorization': 'Bearer $sessionToken'},
      );

      if (response.statusCode == 403) {
        throw AgrosmartNotOwnedException(agrosmartId);
      }

      if (response.statusCode != 200) {
        debugPrint(
          'Error fetching metrics: ${response.statusCode} - ${response.body}',
        );
        return null;
      }

      final data = jsonDecode(response.body)['data'];
      if (data is List<dynamic>) {
        return data;
      }

      return null;
    } on AgrosmartNotOwnedException {
      rethrow;
    } catch (e) {
      debugPrint('getAgrosmartMetrics failed: $e');
      return null;
    }
  }

  Future<bool> deleteAgrosmart(String agrosmartId) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    try {
      final sessionToken = getToken();
      final response = await httpClient.delete(
        Uri.parse(
          '$apiUrl/agrosmart',
        ).replace(queryParameters: {"id": agrosmartId}),
        headers: {
          'Authorization': 'Bearer $sessionToken',
          "contentType": "text/plain",
        },
      );

      if (response.statusCode != 200) {
        debugPrint(
          'Error fetching metrics: ${response.statusCode} - ${response.body}',
        );
        return false;
      }
      return true;
    } catch (e) {
      debugPrint('deleteAgrosmart failed: $e');
      return false;
    }
  }

  Future<bool> startHydration(String macAddress, int hydrationDuration) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    try {
      final sessionToken = getToken();
      final response = await httpClient.patch(
        Uri.parse('$apiUrl/agrosmart_control'),
        headers: {'Authorization': 'Bearer $sessionToken'},
        body: {
          "macAddress": macAddress,
          "hydrate": hydrationDuration.toString(),
          "humidify": "0",
        },
      );

      if (response.statusCode != 200) {
        debugPrint(
          'Error fetching metrics: ${response.statusCode} - ${response.body}',
        );
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('startHydration failed: $e');
      return false;
    }
  }

  Future<bool> startHumidification(
    String macAddress,
    int humidificationDuration,
  ) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    try {
      final sessionToken = getToken();
      final response = await httpClient.patch(
        Uri.parse('$apiUrl/agrosmart_control'),
        headers: {'Authorization': 'Bearer $sessionToken'},
        body: {
          "macAddress": macAddress,
          "hydrate": "0",
          "humidify": humidificationDuration.toString(),
        },
      );

      if (response.statusCode != 200) {
        debugPrint(
          'Error fetching metrics: ${response.statusCode} - ${response.body}',
        );
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('startHumidification failed: $e');
      return false;
    }
  }

  Future<bool> changeAlias(String macAddress, String newAlias) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final Map<String, dynamic> body = {
        'macAddress': macAddress,
        'alias': newAlias,
      };

      final url = Uri.parse('$apiUrl/agrosmart');
      final response = await httpClient.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $sessionToken",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint('PATCH error: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('changeAlias failed: $e');
      return false;
    }
  }
}
