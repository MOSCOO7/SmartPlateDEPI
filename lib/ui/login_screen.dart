import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../logic/providers.dart';
import '../app/app_strings.dart';
import '../widgets/brand_logo.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({this.onLocaleChanged, super.key});

  final ValueChanged<Locale>? onLocaleChanged;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _loading = false;

  Future<void> _signIn() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await ref.read(authServiceProvider).signInWithGoogle();
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled ||
          e.description?.contains('Account reauth failed') == true) {
        _showError();
      }
    } catch (_) {
      _showError();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppStrings.of(context).text(
            'Google sign-in failed. Please try again.',
            'تعذّر تسجيل الدخول عبر Google. حاول مرة أخرى.',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLogo(height: 40),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: _loading ? null : _signIn,
                  icon: _loading
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.login),
                  label: Text(
                    strings.text(
                      'Sign in with Google',
                      'تسجيل الدخول عبر Google',
                    ),
                  ),
                ),
                if (widget.onLocaleChanged != null)
                  TextButton(
                    onPressed: () => widget.onLocaleChanged!(
                      Locale(strings.isArabic ? 'en' : 'ar'),
                    ),
                    child: Text(strings.text('العربية', 'English')),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
