import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/estimate.dart';

class ApiService {
  // For local testing on Chrome/Windows:
  static const String baseUrl = 'http://localhost:5000/api';

  // Later after Render deploy, we will replace it with:
  // static const String baseUrl = 'https://your-render-url.onrender.com/api';

  static Future<List<Estimate>> getEstimates() async {
    final response = await http.get(Uri.parse('$baseUrl/estimates'));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => Estimate.fromJson(item)).toList();
    } else {
      throw Exception(
        'Failed to load estimates. Status: ${response.statusCode}, Body: ${response.body}',
      );
    }
  }

  static Future<void> createEstimate(Map<String, dynamic> estimateData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/estimates'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(estimateData),
    );

    if (response.statusCode != 201) {
      throw Exception(
        'Failed to create estimate. Status: ${response.statusCode}, Body: ${response.body}',
      );
    }
  }

  static Future<void> updateEstimate(int id, Map<String, dynamic> estimateData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/estimates/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(estimateData),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update estimate. Status: ${response.statusCode}, Body: ${response.body}',
      );
    }
  }

  static Future<void> deleteEstimate(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/estimates/$id'));

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to delete estimate. Status: ${response.statusCode}, Body: ${response.body}',
      );
    }
  }
}