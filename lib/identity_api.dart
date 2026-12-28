import 'dart:convert';

import 'package:http/http.dart' as http;

class IdentityApi {
  // The address can be supplied when starting the app.
  static const baseUrl = String.fromEnvironment(
    'IDENTITY_API_URL',
    defaultValue: 'http://192.168.0.103:8080/identity/api/v1',
  );

  Future<String> login(String email, String password) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/login'),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'email': email,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 401) {
      throw Exception('Invalid email or password.');
    }

    if (response.statusCode != 200) {
      throw Exception('Login failed. Status: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['access_token'] as String;
  }

  Future<List<Map<String, dynamic>>> getProfiles(String token) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/profiles'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Could not load profiles. Status: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final profiles = data['profiles'] as List<dynamic>;

    return profiles
        .map((profile) => Map<String, dynamic>.from(profile as Map))
        .toList();
  }

  Future<void> logout(String token) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/logout'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Logout failed. Status: ${response.statusCode}');
    }
  }
}