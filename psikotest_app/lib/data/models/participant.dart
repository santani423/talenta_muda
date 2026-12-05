/// Data peserta ujian.
class Participant {
  const Participant({
    required this.id,
    required this.name,
    required this.participantNumber,
    required this.email,
    required this.phone,
    required this.institution,
    required this.birthDate,
  });

  final String id;
  final String name;
  final String participantNumber;
  final String email;
  final String phone;
  final String institution;
  final DateTime birthDate;

  String get firstName => name.split(' ').first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
