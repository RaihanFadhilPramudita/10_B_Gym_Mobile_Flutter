import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:b_10_gym/entity/Pelanggan.dart';

class PelangganClient {
  static const String baseUrl = 'http://10.0.2.2:8000';

  static Future<bool> register(Pelanggan pelanggan) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(pelanggan.toJson()),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Gagal melakukan registrasi');
      }
    } catch (e) {
      throw Exception('Gagal melakukan registrasi: $e');
    }
  }
}