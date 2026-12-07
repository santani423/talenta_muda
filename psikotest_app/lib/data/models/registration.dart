/// Jenis kelamin peserta. [apiValue] sama dengan nilai yang dikirim form web
/// (`gender` pada tabel siswa).
enum Gender {
  male('Laki-laki', 'Laki - Laki'),
  female('Perempuan', 'Perempuan');

  const Gender(this.label, this.apiValue);

  final String label;
  final String apiValue;
}

/// Kelas/batch aktif yang dapat dipilih saat registrasi (tabel `kelas`).
class ClassGroup {
  const ClassGroup({required this.id, required this.name});

  final String id;
  final String name;
}

/// Data form registrasi peserta, setara dengan field form daftar di web.
class RegistrationRequest {
  const RegistrationRequest({
    required this.name,
    required this.email,
    required this.birthPlace,
    required this.birthDate,
    required this.gender,
    required this.classId,
    required this.password,
  });

  final String name;
  final String email;
  final String birthPlace;
  final DateTime birthDate;
  final Gender gender;
  final String classId;
  final String password;
}
