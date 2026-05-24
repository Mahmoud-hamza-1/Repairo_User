// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_messaging_platform_interface/firebase_messaging_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:repairo_app_new/app_router.dart';
import 'package:repairo_app_new/main.dart';

/// Minimal messaging fake so [LoginScreen] can call [FirebaseMessaging.getToken] in tests.
class FakeFirebaseMessaging extends FirebaseMessagingPlatform {
  FakeFirebaseMessaging({super.appInstance});

  static NotificationSettings get _settings => const NotificationSettings(
        alert: AppleNotificationSetting.notSupported,
        announcement: AppleNotificationSetting.notSupported,
        authorizationStatus: AuthorizationStatus.authorized,
        badge: AppleNotificationSetting.notSupported,
        carPlay: AppleNotificationSetting.notSupported,
        lockScreen: AppleNotificationSetting.notSupported,
        notificationCenter: AppleNotificationSetting.notSupported,
        showPreviews: AppleShowPreviewSetting.notSupported,
        timeSensitive: AppleNotificationSetting.notSupported,
        criticalAlert: AppleNotificationSetting.notSupported,
        sound: AppleNotificationSetting.notSupported,
        providesAppNotificationSettings: AppleNotificationSetting.notSupported,
      );

  @override
  FirebaseMessagingPlatform delegateFor({required FirebaseApp app}) =>
      FakeFirebaseMessaging(appInstance: app);

  @override
  FirebaseMessagingPlatform setInitialValues({bool? isAutoInitEnabled}) => this;

  @override
  bool get isAutoInitEnabled => true;

  @override
  Future<RemoteMessage?> getInitialMessage() async => null;

  @override
  void registerBackgroundMessageHandler(BackgroundMessageHandler handler) {}

  @override
  Future<void> deleteToken() async {}

  @override
  Future<String?> getAPNSToken() async => null;

  @override
  Future<String?> getToken({String? vapidKey}) async => 'test-token';

  @override
  Stream<String> get onTokenRefresh => const Stream<String>.empty();

  @override
  Future<NotificationSettings> getNotificationSettings() async => _settings;

  @override
  Future<bool> isSupported() async => true;

  @override
  Future<NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
    bool providesAppNotificationSettings = false,
  }) async =>
      _settings;

  @override
  Future<void> setAutoInitEnabled(bool enabled) async {}

  @override
  Future<void> setForegroundNotificationPresentationOptions({
    required bool alert,
    required bool badge,
    required bool sound,
  }) async {}

  @override
  Future<void> subscribeToTopic(String topic) async {}

  @override
  Future<void> unsubscribeFromTopic(String topic) async {}

  @override
  Future<void> setDeliveryMetricsExportToBigQuery(bool enabled) async {}
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    FirebaseMessagingPlatform.instance = FakeFirebaseMessaging();
  });

  testWidgets('MyApp builds with AppRouter', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(appRouter: AppRouter()));
    await tester.pump();

    expect(find.byType(GetMaterialApp), findsOneWidget);
  });
}
