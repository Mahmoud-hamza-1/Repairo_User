import 'package:repairo_app_new/business_logic/VerifyCubit/verification_states.dart';
import 'package:repairo_app_new/core/constants/app_constants.dart';
import 'package:repairo_app_new/core/services/auth_token_storage.dart';
import 'package:repairo_app_new/data/models/user_model.dart';
import 'package:repairo_app_new/data/repository/verification_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

class VerificationCubit extends Cubit<VerificationStates> {
  final VerificationRepository verificationRepository;

  VerificationCubit(this.verificationRepository) : super(VerificationInitial());

  void onSubmit() {}
  void didnotgetCode() {}

  void verify(String phone, String code, String fcm) async {
    emit(VerificationLoading());
    try {
      if (code == AppConstants.devOtpCode &&
          AppConstants.enableDevOtpBypass) {
        await _completeDevVerification(phone);
        return;
      }

      final user =
          await verificationRepository.verifyNumber(phone, code, fcm);
      emit(VerificationSuccess(user));
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      Get.offAllNamed('mainscreen');
    } catch (e) {
      emit(VerificationError(
        'فشل التحقق. تأكد من الرمز والاتصال بالسيرفر (${AppConstants.baseUrl}).',
      ));
    }
  }

  Future<void> _completeDevVerification(String phone) async {
    const devToken = 'dev_bypass_token';
    await AuthTokenStorage.saveToken(devToken, userName: phone);

    final user = User(
      success: true,
      data: Data(name: 'Test User', phone: phone, accessToken: devToken),
    );

    emit(VerificationSuccess(user));
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
    Get.offAllNamed('mainscreen');
  }
}

//هاد مثال عن استخدام كلاس الايرور هاندلير
//   try {
//   await api.login();
// } catch (e) {
//   final errorMessage = ErrorHandler.handleError(e);
//   emit(LoginErrorState(errorMessage));
// }

//هاد مثال عن استخدام كلاس النيتوورك تشيكينغ
// bool online = await NetworkChecker.isConnected();
// if (!online) {
//   // أعرض alert أو snackBar
//   print("لا يوجد اتصال بالإنترنت");
// }

//هاد مثال عن استخدام كلاس النوتفيكيشن
// await NotificationService.init();

// NotificationService.showNotification(
//   id: 1,
//   title: "أهلاً محمد 👋",
//   body: "تم تسجيل الدخول بنجاح!",
// );
