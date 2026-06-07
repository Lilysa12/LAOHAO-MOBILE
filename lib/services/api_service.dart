import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api/customer';

  static Future<List<dynamic>> getMenus() async {
    final response = await http.get(Uri.parse('$baseUrl/menus'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Gagal mengambil menu');
  }
}
