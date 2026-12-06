import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../models/owned_agrosmart.dart';
import '../../utils.dart';
import '../../utils/authenticated_http_client.dart';
import '../../utils/base_repository.dart';

class HomeRepository extends BaseRepository {
  // Its requests are about the agrosmarts of the user: a 403 means that one of
  // them isn't associated with the user anymore
  @override
  final httpClient = AuthenticatedHttpClient(
    forbiddenMessage: agrosmartNotOwnedMessage,
  );

  Future<List<OwnedAgrosmart>?> getAgrosmarts() async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final sessionToken = getToken();

      final response = await httpClient.get(
        Uri.parse('$apiUrl/agrosmart'),
        headers: {"Authorization": "Bearer $sessionToken"},
      );

      if (response.statusCode != 200) {
        debugPrint(
          "Error during login: ${response.statusCode} - ${response.body}",
        );
        return null;
      }

      final agrosmarts = jsonDecode(response.body)["data"];
      if (agrosmarts == null || agrosmarts.isEmpty) return null;

      return (agrosmarts as List<dynamic>)
          .map((agrosmartJson) => OwnedAgrosmart.fromJson(agrosmartJson))
          .toList();
    } catch (e) {
      debugPrint('getAgrosmarts failed: $e');
      return null;
    }
  }

  Future<dynamic> getAgrosmarMetrics(String agrosmarId) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final sessionToken = getToken();

      final response = await httpClient.get(
        Uri.parse(
          '$apiUrl/agrosmart_metrics',
        ).replace(queryParameters: {"id": agrosmarId, "limit": "1"}),
        headers: {"Authorization": "Bearer $sessionToken"},
      );

      if (response.statusCode == 403) {
        throw AgrosmartNotOwnedException(agrosmarId);
      }

      if (response.statusCode != 200) {
        debugPrint(
          "Error fetching metrics: ${response.statusCode} - ${response.body}",
        );
        return null;
      }

      return jsonDecode(response.body)["data"];
    } on AgrosmartNotOwnedException {
      rethrow;
    } catch (e) {
      debugPrint('getAgrosmarMetrics failed: $e');
      return null;
    }
  }
}
