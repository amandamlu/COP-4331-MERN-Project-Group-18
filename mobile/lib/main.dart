
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/verify_email_screen.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(const SplintApp());
}

class SplintApp extends StatelessWidget {
  const SplintApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SPLINT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D6EFD),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        useMaterial3: true,
      ),
      home: const AppController(),
    );
  }
}

class AppController extends StatefulWidget {
  const AppController({super.key});

  @override
  State<AppController> createState() => _AppControllerState();
}

class _AppControllerState extends State<AppController> {
  String? authToken;
  String? resetToken;
  String? verificationToken;

  bool showRegister = false;
  bool showResetPassword = false;
  bool showVerifyEmail = false;

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();

    // Listen for links while SPLINT is already running.
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleIncomingLink,
    );

    // Check whether SPLINT was launched through an email link.
    _checkInitialLink();
  }

  Future<void> _checkInitialLink() async {
    final uri = await _appLinks.getInitialLink();

    if (uri != null) {
      _handleIncomingLink(uri);
    }
  }

  void _handleIncomingLink(Uri uri) {
    if (uri.host != 'lamp.alugo.org') {
      return;
    }

    final token = uri.queryParameters['token'];

    if (token == null || token.isEmpty) {
      return;
    }

    setState(() {
      showRegister = false;

      if (uri.path == '/reset-password') {
        resetToken = token;
        verificationToken = null;
        showResetPassword = true;
        showVerifyEmail = false;
      } else if (uri.path == '/verify-email') {
        verificationToken = token;
        resetToken = null;
        showVerifyEmail = true;
        showResetPassword = false;
      }
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  void handleLogin(String token) {
    setState(() {
      authToken = token;
      resetToken = null;
      verificationToken = null;
      showRegister = false;
      showResetPassword = false;
      showVerifyEmail = false;
    });
  }

  void handleLogout() {
    setState(() {
      authToken = null;
      resetToken = null;
      verificationToken = null;
      showRegister = false;
      showResetPassword = false;
      showVerifyEmail = false;
    });
  }

  void handleRegisterPressed() {
    setState(() {
      showRegister = true;
      showResetPassword = false;
      showVerifyEmail = false;
      resetToken = null;
      verificationToken = null;
    });
  }

  void handleResetPasswordPressed() {
    setState(() {
      showRegister = false;
      showResetPassword = true;
      showVerifyEmail = false;
      resetToken = null;
      verificationToken = null;
    });
  }

  void handleVerifyEmailPressed() {
    setState(() {
      showRegister = false;
      showResetPassword = false;
      showVerifyEmail = true;
      resetToken = null;
      verificationToken = null;
    });
  }

  void handleBackToLogin() {
    setState(() {
      showRegister = false;
      showResetPassword = false;
      showVerifyEmail = false;
      resetToken = null;
      verificationToken = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (authToken != null) {
      return DashboardScreen(
        token: authToken!,
        onLogout: handleLogout,
      );
    }

    if (showRegister) {
      return RegisterScreen(
        onBackToLogin: handleBackToLogin,
      );
    }

    if (showResetPassword) {
      return ResetPasswordScreen(
        token: resetToken,
        onBackToLogin: handleBackToLogin,
      );
    }

    if (showVerifyEmail) {
      return VerifyEmailScreen(
        token: verificationToken,
        onBackToLogin: handleBackToLogin,
      );
    }

    return LoginScreen(
      onLoginSuccess: handleLogin,
      onRegisterPressed: handleRegisterPressed,
      onForgotPasswordPressed: handleResetPasswordPressed,
      onResendVerificationPressed: handleVerifyEmailPressed,
    );
  }
}
