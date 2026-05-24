import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:repairo_app_new/core/services/firebase_api.dart';
import 'package:repairo_app_new/core/services/local_notiffication_service.dart';
import 'package:repairo_app_new/firebase_options.dart';

Completer<void>? _firebaseReady;

/// يبدأ تهيئة Firebase والإشعارات دون حجب [runApp].
void startFirebaseBootstrap() {
  unawaited(ensureFirebaseInitialized());
}

/// ينتظر اكتمال التهيئة (مثلاً من شاشة الدخول لـ FCM).
Future<void> ensureFirebaseInitialized() async {
  if (Firebase.apps.isNotEmpty) return;
  if (_firebaseReady != null) return _firebaseReady!.future;

  _firebaseReady = Completer<void>();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await LocalNotifications.init();
    await FirebaseApi().initNotiffications();
    _firebaseReady!.complete();
  } catch (e, st) {
    _firebaseReady!.completeError(e, st);
    _firebaseReady = null;
    rethrow;
  }
}
