class AppConstants {
  // static const baseaddress = 'repairo.icu';
  // static const baseUrl = 'https://$baseaddress/api';

  static const baseaddress = '192.168.1.109';
  static const baseUrl = 'http://$baseaddress:8000/api';
  static const Duration connectionTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const String defaultLanguage = "ar";
  static const int itemsPerPage = 20;

  // مفاتيح الـ APIs
  static const String googleMapsApiKey = "YOUR_GOOGLE_MAPS_API_KEY";

  static const String firebaseServerKey = "YOUR_FIREBASE_SERVER_KEY";
  // روابط صور افتراضية
  static const String defaultUserImage = "https://example.com/default_user.png";

  /// رمز اختبار — يُرسل للسيرفر مثل أي رمز؛ يجب أن يقبله الـ backend.
  static const String devOtpCode = '0000';

  /// إن true: يتخطى API ويستخدم توكن وهمي (لن تعمل طلبات الشاشة الرئيسية).
  static const bool enableDevOtpBypass = false;
}
