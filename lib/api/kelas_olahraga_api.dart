import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:b_10_gym/View/models/kelas_olahraga_model.dart';

class KelasOlahragaApi {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Get all kelas
  static Future<List<KelasOlahraga>> getKelas() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/kelas'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'] as List;
        return data.map((json) => KelasOlahraga.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load kelas');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Create new kelas
  static Future<KelasOlahraga> createKelas(KelasOlahraga kelas) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/kelas'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(kelas.toJson()),
      );

      if (response.statusCode == 201) {
        return KelasOlahraga.fromJson(jsonDecode(response.body)['data']);
      } else {
        throw Exception('Failed to create kelas');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Update kelas
  static Future<KelasOlahraga> updateKelas(KelasOlahraga kelas) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/kelas/${kelas.idKelas}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(kelas.toJson()),
      );

      if (response.statusCode == 200) {
        return KelasOlahraga.fromJson(jsonDecode(response.body)['data']);
      } else {
        throw Exception('Failed to update kelas');
      }
    } catch (e) {
      throw Exception('Error: $e'); 
    }
  }

  // Delete kelas
  static Future<void> deleteKelas(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/kelas/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete kelas');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}