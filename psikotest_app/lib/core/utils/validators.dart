import 'package:flutter/widgets.dart';

/// Validasi form sederhana di sisi frontend.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static String? email(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Email wajib diisi';
    if (!_email.hasMatch(input)) return 'Format email tidak valid';
    return null;
  }

  /// Validasi wajib isi dengan pesan "[field] wajib diisi".
  static FormFieldValidator<String> required(String field) =>
      (value) => (value?.trim() ?? '').isEmpty ? '$field wajib diisi' : null;

  /// Login: cukup wajib isi. Panjang password mengikuti akun di website.
  static String? loginPassword(String? value) =>
      (value ?? '').isEmpty ? 'Password wajib diisi' : null;

  static String? password(String? value) {
    final input = value ?? '';
    if (input.isEmpty) return 'Password wajib diisi';
    if (input.length < 6) return 'Password minimal 6 karakter';
    return null;
  }
}
