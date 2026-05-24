import 'package:repairo_app_new/core/services/auth_token_storage.dart';
import 'package:repairo_app_new/data/models/user_model.dart';
import 'package:repairo_app_new/data/web_services/verification_webservices.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VerificationRepository {
  final VerificationWebservices verificationWebservices;
  VerificationRepository(this.verificationWebservices);
  Future<User> verifyNumber(String phone, String code, String fcm) async {
    final prefs = await SharedPreferences.getInstance();
    final fcmToken = fcm.isNotEmpty ? fcm : (prefs.getString('fcm') ?? '');
    final data =
        await verificationWebservices.verifyNumber(phone, code, fcmToken);
    final token = data['data']['access_token'] as String;
    final name = data['data']['name']?.toString() ?? 'verified_user';
    await AuthTokenStorage.saveToken(token, userName: name);
    return User.fromJson(data);
  }
}
