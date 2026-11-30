
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String verificationBaseUrl = 'https://lamp.alugo.org';

class VerifyEmailScreen extends StatefulWidget {
  final String? token;
  final VoidCallback onBackToLogin;

  const VerifyEmailScreen({
    super.key,
    this.token,
    required this.onBackToLogin,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final emailController = TextEditingController();

  bool isVerifying = false;
  bool isSending = false;
  bool isVerified = false;

  String? verificationError;
  String? resendError;
  String? resendMessage;

  bool get hasToken =>
      widget.token != null && widget.token!.isNotEmpty;

  @override
  void initState() {
    super.initState();

    if (hasToken) {
      verifyEmail();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> verifyEmail() async {
    setState(() {
      isVerifying = true;
      verificationError = null;
    });

    try {
      final uri = Uri.parse(
        '$verificationBaseUrl/api/auth/verify-email',
      ).replace(
        queryParameters: {'token': widget.token!},
      );

      final response = await http.get(uri);

      final data = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        setState(() {
          isVerified = true;
        });
      } else {
        setState(() {
          verificationError =
              data['error'] ?? 'Verification link is invalid or expired.';
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        verificationError = 'Unable to connect to the backend.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isVerifying = false;
        });
      }
    }
  }

  Future<void> resendVerification() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        resendError = 'Please enter your email address.';
        resendMessage = null;
      });
      return;
    }

    setState(() {
      isSending = true;
      resendError = null;
      resendMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse(
          '$verificationBaseUrl/api/auth/resend-verification',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        setState(() {
          resendMessage = data['message'] ??
              'If this email has an unverified account, a verification link will be sent.';
        });
      } else {
        setState(() {
          resendError = data['error'] ??
              'Unable to resend verification email.';
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        resendError = 'Unable to connect to the backend.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = isVerifying
        ? 'Verifying email'
        : isVerified
            ? 'Email verified'
            : 'Verify your email';

    final subtitle = isVerifying
        ? 'Confirming your verification link...'
        : isVerified
            ? 'Your SPLINT account is ready to use.'
            : 'Enter your account email to receive a new verification link.';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBackToLogin,
        ),
        title: const Text('SPLINT'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 2,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.mark_email_read_outlined,
                      size: 52,
                      color: Color(0xFF0D6EFD),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 28),

                    if (isVerifying) ...[
                      const Center(
                        child: CircularProgressIndicator(),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Checking verification token...',
                        textAlign: TextAlign.center,
                      ),
                    ],

                    if (isVerified) ...[
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 36,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Email verified successfully!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.green),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: widget.onBackToLogin,
                        child: const Text('Continue to Sign In'),
                      ),
                    ],

                    if (!isVerifying && !isVerified) ...[
                      if (verificationError != null) ...[
                        _messageBox(
                          verificationError!,
                          isError: true,
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (resendError != null) ...[
                        _messageBox(
                          resendError!,
                          isError: true,
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (resendMessage != null) ...[
                        _messageBox(
                          resendMessage!,
                          isError: false,
                        ),
                        const SizedBox(height: 16),
                      ],

                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          hintText: 'Enter your email',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 18),

                      ElevatedButton(
                        onPressed:
                            isSending ? null : resendVerification,
                        child: isSending
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Resend Verification Email',
                              ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _messageBox(
    String message, {
    required bool isError,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError
            ? Colors.red.shade50
            : Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: isError
              ? Colors.red.shade800
              : Colors.green.shade800,
        ),
      ),
    );
  }
}
