import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/responsive_center.dart';
import '../../data/models/registration.dart';
import '../../data/repositories/auth_repository.dart';
import 'widgets/auth_error_banner.dart';

/// Registrasi peserta, setara dengan halaman "Daftar Akun" di web.
///
/// Bila berhasil, halaman ditutup dengan mengembalikan email peserta agar
/// form login dapat langsung terisi.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _birthPlaceController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _birthPlaceFocus = FocusNode();

  DateTime? _birthDate;
  Gender _gender = Gender.male;
  String? _classId;

  List<ClassGroup>? _classes;
  bool _classesFailed = false;

  bool _isSubmitting = false;
  bool _submittedOnce = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _birthPlaceController.dispose();
    _birthDateController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _birthPlaceFocus.dispose();
    super.dispose();
  }

  Future<void> _loadClasses() async {
    if (_classesFailed) setState(() => _classesFailed = false);
    try {
      final classes = await AppScope.read(context).getClasses();
      if (!mounted) return;
      setState(() {
        _classes = classes;
        if (classes.length == 1) _classId = classes.first.id;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _classesFailed = true);
    }
  }

  Future<void> _pickBirthDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 17, now.month),
      firstDate: DateTime(1950),
      lastDate: now,
      helpText: 'Pilih tanggal lahir',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthDate = picked;
      _birthDateController.text = DateFormatter.fullDate(picked);
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submittedOnce = true;
      _errorMessage = null;
    });
    final invalid = _formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      // Gulir ke field pertama yang belum valid agar pesannya terlihat.
      await Scrollable.ensureVisible(
        invalid.first.context,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        alignment: 0.1,
      );
      return;
    }

    final email = _emailController.text.trim();
    setState(() => _isSubmitting = true);
    try {
      final result = await AppScope.read(context).register(
        RegistrationRequest(
          name: _nameController.text.trim(),
          email: email,
          birthPlace: _birthPlaceController.text.trim(),
          birthDate: _birthDate!,
          gender: _gender,
          classId: _classId!,
          password: _passwordController.text,
        ),
      );
      if (!mounted) return;
      TextInput.finishAutofillContext();
      setState(() => _isSubmitting = false);
      // Server menentukan apakah akun perlu verifikasi email
      // (REGISTRATION_EMAIL_VERIFICATION di .env Laravel).
      await showAppConfirmDialog(
        context,
        title: 'Registrasi Berhasil',
        message: result.verificationRequired
            ? 'Kami telah mengirim link verifikasi ke $email. Buka email '
                  'tersebut untuk mengaktifkan akun, lalu masuk ke aplikasi.'
            : 'Akun Anda sudah aktif. Silakan masuk dengan email dan '
                  'password yang baru Anda daftarkan.',
        confirmLabel: 'Ke Halaman Masuk',
        cancelLabel: null,
        icon: result.verificationRequired
            ? LucideIcons.mailCheck
            : LucideIcons.userCheck,
        iconColor: AppColors.success,
        iconBackground: AppColors.successSoft,
        barrierDismissible: false,
      );
      if (!mounted) return;
      Navigator.of(context).pop(email);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isSubmitting = false;
      });
    }
  }

  void _clearError() {
    if (_errorMessage != null) setState(() => _errorMessage = null);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final enabled = !_isSubmitting;

    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        appBar: const AppTopBar(title: 'Daftar Akun'),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xs,
                AppSpacing.page,
                AppSpacing.xxl,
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
                        Text(
                          'Lengkapi data diri Anda untuk membuat akun peserta.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        AppTextField(
                          controller: _nameController,
                          label: 'Nama Lengkap',
                          hint: 'Masukkan nama lengkap',
                          prefixIcon: LucideIcons.user,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          validator: Validators.required('Nama'),
                          enabled: enabled,
                          onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _emailController,
                          focusNode: _emailFocus,
                          label: 'Email',
                          hint: 'contoh: nama@email.com',
                          prefixIcon: LucideIcons.mail,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: Validators.email,
                          enabled: enabled,
                          onChanged: (_) => _clearError(),
                          onFieldSubmitted: (_) =>
                              _birthPlaceFocus.requestFocus(),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _birthPlaceController,
                          focusNode: _birthPlaceFocus,
                          label: 'Tempat Lahir',
                          hint: 'contoh: Bandung',
                          prefixIcon: LucideIcons.mapPin,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          validator: Validators.required('Tempat lahir'),
                          enabled: enabled,
                          onFieldSubmitted: (_) => _pickBirthDate(),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _birthDateController,
                          label: 'Tanggal Lahir',
                          hint: 'Pilih tanggal lahir',
                          prefixIcon: LucideIcons.calendar,
                          suffixIcon: LucideIcons.chevronDown,
                          readOnly: true,
                          onTap: _pickBirthDate,
                          validator: (_) => _birthDate == null
                              ? 'Tanggal lahir wajib diisi'
                              : null,
                          enabled: enabled,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _GenderSelector(
                          value: _gender,
                          onChanged: enabled
                              ? (gender) => setState(() => _gender = gender)
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _ClassField(
                          classes: _classes,
                          failed: _classesFailed,
                          value: _classId,
                          onChanged: enabled
                              ? (id) => setState(() => _classId = id)
                              : null,
                          onRetry: _loadClasses,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _passwordController,
                          label: 'Password',
                          hint: 'Minimal 6 karakter',
                          prefixIcon: LucideIcons.lock,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          validator: Validators.password,
                          enabled: enabled,
                          onFieldSubmitted: (_) => _submit(),
                        ),
                        AuthErrorBanner(message: _errorMessage),
                        const SizedBox(height: AppSpacing.xxl),
                        AppButton(
                          label: 'Daftar',
                          isLoading: _isSubmitting,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Sudah punya akun?',
                              style: textTheme.bodySmall,
                            ),
                            TextButton(
                              onPressed: enabled
                                  ? () => Navigator.of(context).maybePop()
                                  : null,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs,
                                ),
                                minimumSize: const Size(48, 40),
                              ),
                              child: const Text('Masuk'),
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
      ),
    );
  }
}

/// Pilihan jenis kelamin berupa dua tombol berdampingan (default laki-laki,
/// sama seperti form web).
class _GenderSelector extends StatelessWidget {
  const _GenderSelector({required this.value, required this.onChanged});

  final Gender value;
  final ValueChanged<Gender>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Jenis Kelamin', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.sm),
        Row(
          spacing: AppSpacing.md,
          children: [
            for (final gender in Gender.values)
              Expanded(
                child: _GenderOption(
                  label: gender.label,
                  selected: gender == value,
                  onTap: onChanged == null ? null : () => onChanged!(gender),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    final radius = BorderRadius.circular(AppRadius.md);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: selected ? AppColors.lavenderSoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.6 : 1.2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected ? LucideIcons.circleDot : LucideIcons.circle,
                    size: 18,
                    color: color,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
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

/// Dropdown kelas aktif. Menampilkan status memuat dan tombol coba lagi bila
/// daftar kelas gagal dimuat.
class _ClassField extends StatelessWidget {
  const _ClassField({
    required this.classes,
    required this.failed,
    required this.value,
    required this.onChanged,
    required this.onRetry,
  });

  final List<ClassGroup>? classes;
  final bool failed;
  final String? value;
  final ValueChanged<String?>? onChanged;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final classes = this.classes;
    final loading = classes == null && !failed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Kelas', style: textTheme.labelMedium),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          // Bangun ulang saat daftar kelas selesai dimuat agar pilihan
          // otomatis (bila hanya ada satu kelas) ikut tampil.
          key: ValueKey(classes),
          initialValue: value,
          items: [
            for (final c in classes ?? const <ClassGroup>[])
              DropdownMenuItem(value: c.id, child: Text(c.name)),
          ],
          onChanged: classes == null ? null : onChanged,
          validator: (id) => id == null ? 'Kelas wajib dipilih' : null,
          hint: const Text('Pilih kelas'),
          disabledHint: Text(
            loading ? 'Memuat daftar kelas…' : 'Daftar kelas tidak tersedia',
          ),
          style: textTheme.bodyMedium,
          icon: const Icon(LucideIcons.chevronDown, size: 20),
          borderRadius: BorderRadius.circular(AppRadius.md),
          dropdownColor: AppColors.surface,
          decoration: const InputDecoration(
            prefixIcon: Icon(LucideIcons.users, size: 20),
          ),
        ),
        if (failed)
          Row(
            children: [
              Expanded(
                child: Text(
                  'Gagal memuat daftar kelas.',
                  style: textTheme.bodySmall?.copyWith(color: AppColors.danger),
                ),
              ),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(LucideIcons.refreshCw, size: 16),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
      ],
    );
  }
}
