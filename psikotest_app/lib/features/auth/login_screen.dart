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
import 'widgets/demo_account_card.dart';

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

  Future<void> _openHelp() async {
    final useDemo = await showHelpContactSheet<bool>(
      context,
      extra: Builder(
        builder: (sheetContext) =>
            DemoAccountCard(onUse: () => Navigator.of(sheetContext).pop(true)),
      ),
    );
    if (useDemo == true && mounted) {
      setState(() {
        _identifierController.text = DemoAccountCard.email;
        _passwordController.text = DemoAccountCard.password;
        _errorMessage = null;
      });
    }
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
                                'Masuk untuk melanjutkan ujian',
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                              AppTextField(
                                controller: _identifierController,
                                label: 'Email atau No. Peserta',
                                hint: 'contoh: nama@email.com',
                                prefixIcon: LucideIcons.mail,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.email,
                                  AutofillHints.username,
                                ],
                                validator: Validators.identifier,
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
                                validator: Validators.password,
                                enabled: !_isSubmitting,
                                onChanged: (_) => _clearError(),
                                onFieldSubmitted: (_) => _submit(),
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOut,
                                child: _errorMessage == null
                                    ? const SizedBox(width: double.infinity)
                                    : Padding(
                                        padding: const EdgeInsets.only(
                                          top: AppSpacing.lg,
                                        ),
                                        child: _ErrorBanner(
                                          message: _errorMessage!,
                                        ),
                                      ),
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                              AppButton(
                                label: 'Masuk',
                                isLoading: _isSubmitting,
                                onPressed: _submit,
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'Belum punya akun atau lupa password?',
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

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.dangerSoft,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              LucideIcons.circleAlert,
              size: 18,
              color: AppColors.danger,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
