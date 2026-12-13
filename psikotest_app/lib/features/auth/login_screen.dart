import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/help_contact_sheet.dart';
import '../../core/widgets/illustrations.dart';
import '../../core/widgets/responsive_center.dart';
import '../../data/repositories/auth_repository.dart';
import '../../navigation/app_routes.dart';
import 'widgets/auth_error_banner.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _isSubmitting = false;
  bool _submittedOnce = false;
  String? _errorMessage;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submittedOnce = true;
      _errorMessage = null;
    });
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await AppScope.read(
        context,
      ).login(_identifierController.text, _passwordController.text);
      if (!mounted) return;
      TextInput.finishAutofillContext();
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isSubmitting = false;
      });
    }
  }

  Future<void> _openHelp() => showHelpContactSheet<void>(context);

  /// Setelah registrasi berhasil, halaman daftar mengembalikan email peserta
  /// agar langsung terisi di form login.
  Future<void> _openRegister() async {
    FocusScope.of(context).unfocus();
    final email = await Navigator.of(
      context,
    ).pushNamed<String>(AppRoutes.register);
    if (email == null || !mounted) return;
    setState(() {
      _identifierController.text = email;
      _passwordController.clear();
      _errorMessage = null;
    });
  }

  void _clearError() {
    if (_errorMessage != null) setState(() => _errorMessage = null);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Stack(
            children: [
              const Positioned.fill(child: SoftWaveBackground(showTop: false)),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl,
                      vertical: AppSpacing.xxl,
                    ),
                    child: ResponsiveCenter(
                      maxWidth: 440,
                      child: AutofillGroup(
                        child: Form(
                          key: _formKey,
                          autovalidateMode: _submittedOnce
                              ? AutovalidateMode.onUserInteraction
                              : AutovalidateMode.disabled,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Center(child: AppLogo(size: 80)),
                              const SizedBox(height: AppSpacing.md),
                              const Center(child: AppWordmark(fontSize: 30)),
                              const SizedBox(height: AppSpacing.xxl),
                              Text(
                                'Selamat Datang',
                                textAlign: TextAlign.center,
                                style: textTheme.headlineSmall,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                'Masuk dengan akun yang sama dengan website',
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                              AppTextField(
                                controller: _identifierController,
                                label: 'Email',
                                hint: 'contoh: nama@email.com',
                                prefixIcon: LucideIcons.mail,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.email,
                                  AutofillHints.username,
                                ],
                                validator: Validators.email,
                                enabled: !_isSubmitting,
                                onChanged: (_) => _clearError(),
                                onFieldSubmitted: (_) =>
                                    _passwordFocus.requestFocus(),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _passwordController,
                                focusNode: _passwordFocus,
                                label: 'Password',
                                hint: 'Masukkan password',
                                prefixIcon: LucideIcons.lock,
                                isPassword: true,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                validator: Validators.loginPassword,
                                enabled: !_isSubmitting,
                                onChanged: (_) => _clearError(),
                                onFieldSubmitted: (_) => _submit(),
                              ),
                              AuthErrorBanner(message: _errorMessage),
                              const SizedBox(height: AppSpacing.xxl),
                              AppButton(
                                label: 'Masuk',
                                isLoading: _isSubmitting,
                                onPressed: _submit,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppButton(
                                label: 'Daftar Akun Baru',
                                icon: LucideIcons.userPlus,
                                variant: AppButtonVariant.outline,
                                onPressed: _isSubmitting ? null : _openRegister,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'Lupa password atau ada kendala?',
                                    style: textTheme.bodySmall,
                                  ),
                                  TextButton(
                                    onPressed: _isSubmitting ? null : _openHelp,
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.xs,
                                      ),
                                      minimumSize: const Size(48, 40),
                                    ),
                                    child: const Text('Hubungi Administrator'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
