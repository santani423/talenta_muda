/// Data peserta dari tabel `siswa` (GET /api/peserta/profil).
class Participant {
  const Participant({
    required this.id,
    required this.name,
    required this.email,
    this.participantNumber,
    this.className,
    this.gender,
    this.birthPlace,
    this.birthDate,
  });

  factory Participant.fromJson(Map<String, dynamic> json) => Participant(
    id: '${json['id']}',
    name: _string(json['nama']) ?? '-',
    email: _string(json['email']) ?? '-',
    participantNumber: _string(json['nis']),
    className: _string(json['kelas']),
    gender: _string(json['gender']),
    birthPlace: _string(json['tempat_lahir']),
    birthDate: DateTime.tryParse(_string(json['tanggal_lahir']) ?? ''),
  );

  final String id;
  final String name;
  final String email;

  /// NIS; boleh kosong untuk peserta yang mendaftar sendiri.
  final String? participantNumber;

  /// Nama kelas/batch.
  final String? className;
  final String? gender;
  final String? birthPlace;
  final DateTime? birthDate;

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': name,
    'email': email,
    'nis': participantNumber,
    'kelas': className,
    'gender': gender,
    'tempat_lahir': birthPlace,
    'tanggal_lahir': birthDate?.toIso8601String().substring(0, 10),
  };

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  static String? _string(Object? value) {
    if (value == null) return null;
    final text = '$value'.trim();
    return text.isEmpty ? null : text;
  }
}
