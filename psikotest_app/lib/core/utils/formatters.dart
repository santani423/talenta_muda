/// Pemformat tanggal & durasi berbahasa Indonesia tanpa dependensi tambahan.
abstract final class DateFormatter {
  static const List<String> _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// 23 Desember 2026
  static String fullDate(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  /// 23 Des 2026
  static String shortDate(DateTime date) =>
      '${date.day} ${_shortMonths[date.month - 1]} ${date.year}';

  /// Rabu, 23 Desember 2026
  static String dayAndDate(DateTime date) =>
      '${_days[date.weekday - 1]}, ${fullDate(date)}';

  /// 09:00 WIB
  static String time(DateTime date) =>
      '${_two(date.hour)}:${_two(date.minute)} WIB';

  /// 23 Des 2026 · 09:00 WIB
  static String shortDateTime(DateTime date) =>
      '${shortDate(date)} · ${time(date)}';

  static String _two(int value) => value.toString().padLeft(2, '0');
}

abstract final class DurationFormatter {
  /// 01:29:45
  static String clock(Duration duration) {
    final d = duration.isNegative ? Duration.zero : duration;
    final h = d.inHours.toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  /// 1 jam 12 menit / 45 menit 10 detik / 30 detik
  static String readable(Duration duration) {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60);
    final s = duration.inSeconds.remainder(60);
    if (h > 0) return m > 0 ? '$h jam $m menit' : '$h jam';
    if (m > 0) return s > 0 ? '$m menit $s detik' : '$m menit';
    return '$s detik';
  }
}
