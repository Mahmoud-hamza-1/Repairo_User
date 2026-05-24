import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:repairo_app_new/core/constants/app_constants.dart';
import 'package:repairo_app_new/core/services/auth_token_storage.dart';
import 'package:http/http.dart' as http;

class TechniciansWebservices {
  // Future<List<dynamic>> getTechniciansFromAPI({
  //   String? search,
  //   double? rating,
  //   String? jobCategoryId,
  // }) async {
  //   try {
  //     // بناء الـ URI مع query parameters بشكل ديناميكي
  //     final uri = Uri.parse('${AppConstants.baseUrl}/user/technician').replace(
  //       queryParameters: {
  //         if (search != null && search.isNotEmpty) 'search': search,
  //         if (rating != null) 'rating': rating.toString(),
  //         if (jobCategoryId != null && jobCategoryId.isNotEmpty)
  //           'job_category_id': jobCategoryId,
  //       },
  //     );
  //     final response = await http.get(uri);
  //     if (response.statusCode == 200) {
  //       final jsonData = json.decode(response.body);
  //       return jsonData['technicians']; // عدل حسب الـ response الحقيقي
  //     } else {
  //       throw Exception('Failed to load technicians: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('WebService error: $e');
  //     throw Exception('Error fetching technicians');
  //   }
  // }

  Future<List<Map<String, dynamic>>> getAlltechnicians({
    String? search,
    double? rating,
    String? jobCategoryId,
  }) async {
    debugPrint('insideee webser $jobCategoryId');
    final token = await AuthTokenStorage.getToken();
    final url = Uri.parse('${AppConstants.baseUrl}/user/technician').replace(
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search, 
        if (rating != null) 'rating': rating.toString(),
        if (jobCategoryId != null && jobCategoryId.isNotEmpty)
          'job_category_id': jobCategoryId,
      },
    );
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print("hhhhhhhhhhhhhhhhhh");

    if (response.statusCode == 200) {
      print('User info: ${response.body}');
      final dataa = jsonDecode(response.body);
      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
        dataa['data'],
      );
      return data;
    } else {
      print(
        'Failed to get technicians: ${response.statusCode} body=${response.body}',
      );
      throw Exception('tech get failed');
    }
  }
}
