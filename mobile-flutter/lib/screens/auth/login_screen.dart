import 'package:flutter/material.dart';

import '../../core/config/api_config.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animated_banner.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/primary_button.dart';

/// Login pengguna menggunakan email dan kata sandi melalui JWT API.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    widget.authController.clearError();

    final emailError = validateEmail(_emailController.text);
    final passwordError = validatePassword(_passwordController.text);
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (emailError != null || passwordError != null) return;

    await widget.authController.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.authController,
          builder: (context, _) {
            final auth = widget.authController;
            final error = auth.error;

            return AutofillGroup(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandMark(size: 44),
                    const SizedBox(height: 38),
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Masuk dan dukung\nUMKM lokal.',
                      style: TextStyle(
                        fontSize: 32,
                        height: 1.13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 11),
                    const Text(
                      'Gunakan akun pembeli yang sama dengan marketplace web '
                      'untuk melihat riwayat dan melanjutkan pesanan.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: AppColors.inkBody,
                      ),
                    ),
                    const SizedBox(height: 26),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTextField(
                            label: 'Email',
                            hintText: 'nama@email.com',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            prefixIcon: Icons.alternate_email_rounded,
                            autofillHints: const [AutofillHints.email],
                            enabled: !auth.isSubmitting,
                            errorText: _emailError,
                            onChanged: (_) {
                              if (_emailError != null) {
                                setState(() => _emailError = null);
                              }
                              auth.clearError();
                            },
                            onSubmitted: (_) => _passwordFocus.requestFocus(),
                          ),
                          const SizedBox(height: 18),
                          AppTextField(
                            label: 'Kata sandi',
                            hintText: 'Masukkan kata sandi',
                            controller: _passwordController,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            prefixIcon: Icons.lock_outline_rounded,
                            autofillHints: const [AutofillHints.password],
                            enabled: !auth.isSubmitting,
                            errorText: _passwordError,
                            onChanged: (_) {
                              if (_passwordError != null) {
                                setState(() => _passwordError = null);
                              }
                              auth.clearError();
                            },
                            onSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: 18),
                          AnimatedBanner(
                            notice: error == null
                                ? null
                                : BannerNotice(error),
                          ),
                          PrimaryButton(
                            label: 'Masuk',
                            icon: Icons.arrow_forward_rounded,
                            isLoading: auth.isSubmitting,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: auth.isSubmitting
                                  ? null
                                  : auth.continueAsGuest,
                              child: const Text('Jelajahi katalog tanpa masuk'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 16,
                            color: AppColors.inkMuted,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Kata sandi tidak disimpan di perangkat. '
                              'Token disimpan melalui secure storage.\n'
                              'API: ${ApiConfig.baseUrl}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                height: 1.55,
                                color: AppColors.inkMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Belum punya akun? Pendaftaran akun pembeli dilakukan '
                      'melalui marketplace web agar data pengguna tetap satu '
                      'sumber.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.55,
                        color: AppColors.inkFaint,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
