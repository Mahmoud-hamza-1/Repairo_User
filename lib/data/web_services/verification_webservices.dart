import 'package:repairo_app_new/core/constants/app_constants.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class VerificationWebservices {
  Future<Map<String, dynamic>> verifyNumber(
    String phone,
    String code,
    String fcm,
  ) async {
    print("0$phone");
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/user/authentication/check-code'),
      body: {'phone': phone, 'code': code, 'fcm_token': fcm},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print(data.toString());
      return data;
    } else {
      print(
        'Verification failed: ${response.statusCode} body=${response.body}',
      );
      throw Exception('Verification failed: ${response.statusCode}');
    }
  }
}
