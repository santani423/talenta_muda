import 'package:flutter/widgets.dart';

/// Validasi form sederhana di sisi frontend.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  /// Menerima email atau nomor peserta.
  static String? identifier(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Email atau No. Peserta wajib diisi';
    if (input.contains('@')) {
      if (!_email.hasMatch(input)) return 'Format email tidak valid';
    } else if (input.length < 6) {
      return 'No. Peserta minimal 6 karakter';
    }
    return null;
  }

  static String? email(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Email wajib diisi';
    if (!_email.hasMatch(input)) return 'Format email tidak valid';
    return null;
  }

  /// Validasi wajib isi dengan pesan "[field] wajib diisi".
  static FormFieldValidator<String> required(String field) =>
      (value) => (value?.trim() ?? '').isEmpty ? '$field wajib diisi' : null;

  static String? password(String? value) {
    final input = value ?? '';
    if (input.isEmpty) return 'Password wajib diisi';
    if (input.length < 6) return 'Password minimal 6 karakter';
    return null;
  }
}
