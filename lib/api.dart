import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Api {
  static const String baseUrl = "https://cmsback.sampaarsh.cloud";

  static Future<Map<String, String>> getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final headers = await getHeaders();
    final response = await http.post(Uri.parse(baseUrl + endpoint), headers: headers, body: jsonEncode(body));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      var err = "Error";
      try { err = jsonDecode(response.body)['error'] ?? "Error"; } catch(e){}
      throw Exception(err);
    }
  }

  static Future<dynamic> patch(String endpoint, Map<String, dynamic> body) async {
    final headers = await getHeaders();
    final response = await http.patch(Uri.parse(baseUrl + endpoint), headers: headers, body: jsonEncode(body));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      var err = "Error";
      try { err = jsonDecode(response.body)['error'] ?? "Error"; } catch(e){}
      throw Exception(err);
    }
  }

  static Future<dynamic> get(String endpoint) async {
    final headers = await getHeaders();
    final response = await http.get(Uri.parse(baseUrl + endpoint), headers: headers);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if(response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else {
      var err = "Error";
      try { err = jsonDecode(response.body)['error'] ?? "Error"; } catch(e){}
      throw Exception(err);
    }
  }
}
