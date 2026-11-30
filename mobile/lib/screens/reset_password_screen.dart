
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String resetPasswordBaseUrl = 'https://lamp.alugo.org';

class ResetPasswordScreen extends StatefulWidget {
  final String? token;
  final VoidCallback onBackToLogin;

  const ResetPasswordScreen({
    super.key,
    this.token,
    required this.onBackToLogin,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isSubmitting = false;
  bool resetComplete = false;
  bool showPassword = false;
  bool showConfirmPassword = false;

  String message = '';
  String error = '';

  bool get hasToken =>
      widget.token != null && widget.token!.trim().isNotEmpty;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Map<String, dynamic> parseResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // The server did not return valid JSON.
    }
    return {};
  }

  Future<void> requestResetLink() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        error = 'Please enter your email address.';
        message = '';
      });
      return;
    }

    setState(() {
      isSubmitting = true;
      error = '';
      message = '';
    });

    try {
      final response = await http.post(
        Uri.parse('$resetPasswordBaseUrl/api/auth/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      final data = parseResponse(response.body);

      if (!mounted) return;

      setState(() {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          message = data['message'] ??
              'If an account exists with this email, a password reset link will be sent.';
        } else {
          error = data['error'] ?? 'Unable to request password reset.';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        error = 'Unable to connect to the backend.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  Future<void> resetPassword() async {
    final newPassword = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (newPassword.length < 8) {
      setState(() {
        error = 'Password must be at least 8 characters.';
        message = '';
      });
      return;
    }

    if (newPassword != confirmPassword) {
      setState(() {
        error = 'Passwords do not match.';
        message = '';
      });
      return;
    }

    setState(() {
      isSubmitting = true;
      error = '';
      message = '';
    });

    try {
      final response = await http.post(
        Uri.parse('$resetPasswordBaseUrl/api/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'token': widget.token,
          'newPassword': newPassword,
        }),
      );

      final data = parseResponse(response.body);

      if (!mounted) return;

      setState(() {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          resetComplete = true;
          message = data['message'] ?? 'Password reset successfully!';
        } else {
          error = data['error'] ??
              'Password reset link is invalid or expired.';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        error = 'Unable to connect to the backend.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  Widget buildMessage(String text, {required bool isError}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isError
            ? Colors.red.withValues(alpha: 0.08)
            : Colors.green.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isError ? Colors.red.shade200 : Colors.green.shade200,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isError ? Colors.red.shade800 : Colors.green.shade800,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool obscureText = false,
    VoidCallback? toggleVisibility,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: label == 'Email Address'
              ? TextInputType.emailAddress
              : TextInputType.text,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: toggleVisibility == null
                ? null
                : IconButton(
                    onPressed: toggleVisibility,
                    icon: Icon(
                      obscureText
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildPrimaryButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isSubmitting ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0D6EFD),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                text,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = !hasToken
        ? 'Reset password'
        : resetComplete
            ? 'Password updated'
            : 'Choose a new password';

    final subtitle = !hasToken
        ? "Enter your account email and we'll send you a password reset link."
        : resetComplete
            ? 'Your password has been reset.'
            : 'Enter a new password of at least 8 characters for your account.';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'SPLINT',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF0D6EFD),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 28),

                  if (error.isNotEmpty)
                    buildMessage(error, isError: true),

                  if (message.isNotEmpty)
                    buildMessage(message, isError: false),

                  if (!hasToken) ...[
                    buildTextField(
                      label: 'Email Address',
                      hint: 'Enter your account email',
                      controller: emailController,
                    ),
                    const SizedBox(height: 22),
                    buildPrimaryButton(
                      text: 'Send Reset Link',
                      onPressed: requestResetLink,
                    ),
                  ] else if (resetComplete) ...[
                    buildPrimaryButton(
                      text: 'Sign In with New Password',
                      onPressed: widget.onBackToLogin,
                    ),
                  ] else ...[
                    buildTextField(
                      label: 'New Password',
                      hint: 'At least 8 characters',
                      controller: passwordController,
                      obscureText: !showPassword,
                      toggleVisibility: () {
                        setState(() {
                          showPassword = !showPassword;
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    buildTextField(
                      label: 'Confirm New Password',
                      hint: 'Re-enter new password',
                      controller: confirmPasswordController,
                      obscureText: !showConfirmPassword,
                      toggleVisibility: () {
                        setState(() {
                          showConfirmPassword = !showConfirmPassword;
                        });
                      },
                    ),
                    const SizedBox(height: 22),
                    buildPrimaryButton(
                      text: 'Reset Password',
                      onPressed: resetPassword,
                    ),
                  ],

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: widget.onBackToLogin,
                    child: const Text('Back to sign in'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
