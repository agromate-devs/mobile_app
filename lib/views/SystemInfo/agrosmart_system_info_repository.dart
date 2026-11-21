import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils.dart';
import '../../utils/base_repository.dart';
import 'agrosmart_system_info_model.dart';

class AgrosmartSystemInfoRepository extends BaseRepository {
  final String macAddress;

  AgrosmartSystemInfoRepository({required this.macAddress});

  Future<AgrosmartSystemInfoModel?> getSystemInfo() async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final url = Uri.parse('$apiUrl/agrosmart_control');
      final response = await httpClient.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $sessionToken",
        },
        body: jsonEncode({'macAddress': macAddress, 'action': 'info'}),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded['success'] == true) {
          return AgrosmartSystemInfoModel.fromJson(
            jsonDecode(decoded['message']),
          );
        }
        return null;
      } else {
        debugPrint(
          'getSystemInfo error: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('getSystemInfo failed: $e');
      return null;
    }
  }

  Future<bool> updateAgrosmart() async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final url = Uri.parse('$apiUrl/agrosmart_control');
      final response = await httpClient.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $sessionToken",
        },
        body: jsonEncode({'macAddress': macAddress, 'action': 'update'}),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint(
          'updateAgrosmart error: ${response.statusCode} - ${response.body}',
        );
        return false;
      }
    } catch (e) {
      debugPrint('updateAgrosmart failed: $e');
      return false;
    }
  }

  Future<bool> rebootAgrosmart() async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final url = Uri.parse('$apiUrl/agrosmart_control');
      final response = await httpClient.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $sessionToken",
        },
        body: jsonEncode({'macAddress': macAddress, 'action': 'reboot'}),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint(
          'rebootAgrosmart error: ${response.statusCode} - ${response.body}',
        );
        return false;
      }
    } catch (e) {
      debugPrint('rebootAgrosmart failed: $e');
      return false;
    }
  }
}
