import 'dart:convert';
import 'package:repairo_app_new/core/constants/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CategoriesTreeWebservices {
  Future<List<Map<String, dynamic>>> getCategoriesTree() async {
    final prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('auth_token');
    final url = Uri.parse('${AppConstants.baseUrl}/categorie/tree');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      print('categories tree info: ${response.body}');
      final dataa = jsonDecode(response.body);
      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
        dataa['data'],
      );
      return data;
    } else {
      print(
        'Failed to get categories tree: ${response.statusCode} body=${response.body} token=${token == null ? 'null' : 'set'}',
      );
      throw Exception('cat tree failed');
    }
  }
}
