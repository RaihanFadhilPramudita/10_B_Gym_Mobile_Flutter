import 'dart:convert';
import 'package:http/http.dart' as http;

class MembershipService {
  static const String baseUrl = 'http://10.0.2.2:8000/api/berlangganan';

  static Future<Map<String, dynamic>> subscribe({
    required int userId,
    required String membershipType,
    required String paymentMethod,
  }) async {
    try {
      // First get user data to ensure we have all required fields
      final userResponse = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/pelanggan/$userId'),
        headers: {'Accept': 'application/json'},
      );

      if (userResponse.statusCode != 200) {
        return {
          'success': false,
          'message': 'Failed to get user data',
        };
      }

      final userData = json.decode(userResponse.body)['data'];

      final response = await http.post(
        Uri.parse('$baseUrl/subscribe'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
        body: json.encode({
          'id_pelanggan': userId,
          'membership_type': membershipType,
          'payment_method': paymentMethod,
          'nama_pelanggan': userData['nama_pelanggan'],
          'email': userData['email'],
          'no_telepon': userData['no_telepon'],
        }),
      );

      final responseData = json.decode(response.body);
      
      if (response.statusCode == 201 && responseData['status'] == 'success') {
        return {
          'success': true,
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Unknown error occurred',
        };
      }
    } catch (e) {
      if (e is FormatException) {
        return {
          'success': false,
          'message': 'Invalid server response. Please try again later.',
        };
      }
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> checkStatus(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/status/$userId'),
        headers: {'Accept': 'application/json'},
      );

      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['status'] == 'success') {
        return {
          'success': true,
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Unknown error occurred',
        };
      }
    } catch (e) {
      if (e is FormatException) {
        return {
          'success': false,
          'message': 'Invalid server response. Please try again later.',
        };
      }
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> renewMembership(int membershipId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/renew/$membershipId'),
        headers: {'Accept': 'application/json'},
      );

      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['status'] == 'success') {
        return {
          'success': true,
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Unknown error occurred',
        };
      }
    } catch (e) {
      if (e is FormatException) {
        return {
          'success': false,
          'message': 'Invalid server response. Please try again later.',
        };
      }
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }
}