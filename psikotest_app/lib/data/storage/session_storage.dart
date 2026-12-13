import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan lokal kecil: token login, profil peserta terakhir, dan
/// jawaban yang belum berhasil dikirim ke server (agar tidak hilang saat
/// koneksi putus atau aplikasi ditutup).
///
/// Status ujian (part aktif, waktu, jawaban tersimpan) tetap bersumber dari
/// server; data di sini hanya antrean sementara.
abstract interface class SessionStorage {
  Future<String?> readToken();

  Future<void> writeToken(String? token);

  Future<Map<String, dynamic>?> readProfile();

  Future<void> writeProfile(Map<String, dynamic>? profile);

  /// Jawaban yang belum terkirim untuk satu part: `{soalId: jawabanJson}`.
  Future<Map<String, Object?>> readPendingAnswers(String partKey);

  Future<void> writePendingAnswers(String partKey, Map<String, Object?> data);

  Future<void> clear();
}

class SharedPrefsSessionStorage implements SessionStorage {
  static const _tokenKey = 'peserta.token';
  static const _profileKey = 'peserta.profil';
  static const _pendingPrefix = 'peserta.pending.';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<String?> readToken() async => (await _prefs).getString(_tokenKey);

  @override
  Future<void> writeToken(String? token) async {
    final prefs = await _prefs;
    token == null
        ? await prefs.remove(_tokenKey)
        : await prefs.setString(_tokenKey, token);
  }

  @override
  Future<Map<String, dynamic>?> readProfile() async {
    final raw = (await _prefs).getString(_profileKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> writeProfile(Map<String, dynamic>? profile) async {
    final prefs = await _prefs;
    profile == null
        ? await prefs.remove(_profileKey)
        : await prefs.setString(_profileKey, jsonEncode(profile));
  }

  @override
  Future<Map<String, Object?>> readPendingAnswers(String partKey) async {
    final raw = (await _prefs).getString('$_pendingPrefix$partKey');
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } on FormatException {
      return {};
    }
  }

  @override
  Future<void> writePendingAnswers(
    String partKey,
    Map<String, Object?> data,
  ) async {
    final prefs = await _prefs;
    data.isEmpty
        ? await prefs.remove('$_pendingPrefix$partKey')
        : await prefs.setString('$_pendingPrefix$partKey', jsonEncode(data));
  }

  @override
  Future<void> clear() async {
    final prefs = await _prefs;
    for (final key in prefs.getKeys()) {
      if (key.startsWith('peserta.')) await prefs.remove(key);
    }
  }
}

/// Penyimpanan di memori (untuk pengujian).
class MemorySessionStorage implements SessionStorage {
  String? token;
  Map<String, dynamic>? profile;
  final Map<String, Map<String, Object?>> pending = {};

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String? value) async => token = value;

  @override
  Future<Map<String, dynamic>?> readProfile() async => profile;

  @override
  Future<void> writeProfile(Map<String, dynamic>? value) async =>
      profile = value;

  @override
  Future<Map<String, Object?>> readPendingAnswers(String partKey) async => {
    ...?pending[partKey],
  };

  @override
  Future<void> writePendingAnswers(
    String partKey,
    Map<String, Object?> data,
  ) async {
    data.isEmpty ? pending.remove(partKey) : pending[partKey] = {...data};
  }

  @override
  Future<void> clear() async {
    token = null;
    profile = null;
    pending.clear();
  }
}
