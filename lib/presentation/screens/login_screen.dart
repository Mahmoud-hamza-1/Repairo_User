import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:repairo_app_new/core/bootstrap/firebase_bootstrap.dart';
import 'package:repairo_app_new/presentation/widgets/login_form.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? deviceToken;

  @override
  void initState() {
    super.initState();
    ensureFirebaseInitialized().then((_) => getToken());
  }

  Future<void> getToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (!mounted) return;
      setState(() {
        deviceToken = token;
      });
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm', token);
      }
      debugPrint('Device Token: $token');
    } catch (e) {
      debugPrint('Failed to get FCM token: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: LoginForm(),
    );
  }
}
