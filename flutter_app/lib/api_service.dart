import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  // Temporarily hardcode to test
  final String _baseUrl = "http://192.168.137.164:3000";

  /// Fetches a new anonymous user ID from the NestJS backend.
  Future<String?> getAnonymousUserId() async {
    try {
      print("Calling: $_baseUrl/users/anonymous");
      final response = await http.post(Uri.parse('$_baseUrl/users/anonymous'));
      print(
        "User creation - Status: ${response.statusCode}, Body: ${response.body}",
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['userId'];
      }
    } catch (e) {
      print("Error getting user ID: $e");
    }
    return null;
  }

  /// Fetches all history for a given user ID.
  Future<List<Map<String, dynamic>>> getHistory(String userId) async {
    try {
      print("Calling: $_baseUrl/history/$userId");
      final response = await http.get(Uri.parse('$_baseUrl/history/$userId'));
      print(
        "Get history - Status: ${response.statusCode}, Body: ${response.body}",
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print("Error fetching history: $e");
    }
    return [];
  }

  /// Saves a new translation to the backend.
  Future<bool> saveHistory(Map<String, String> historyData) async {
    try {
      print("=== SAVE HISTORY ===");
      print("URL: $_baseUrl/history");
      print("Data: $historyData");

      final response = await http.post(
        Uri.parse('$_baseUrl/history'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(historyData),
      );

      print("Status: ${response.statusCode}");
      print("Response: ${response.body}");
      print("===================");

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error saving history: $e");
    }
    return false;
  }
}
