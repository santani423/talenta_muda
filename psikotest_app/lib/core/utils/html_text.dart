/// Mengubah HTML sederhana dari website (instruksi/soal yang ditulis admin,
/// mis. `Teks <br> baris baru`) menjadi teks biasa untuk ditampilkan.
///
/// Mengikuti cara browser: spasi & baris baru di sumber diringkas, sedangkan
/// `<br>` dan akhir paragraf/daftar menjadi baris baru.
String htmlToPlainText(String html) {
  var text = html.replaceAll(RegExp(r'\s+'), ' ');
  text = text
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(
        RegExp(r'</(p|div|h[1-6]|ol|ul|table)>', caseSensitive: false),
        '\n\n',
      )
      .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '\n• ')
      .replaceAll(RegExp(r'</tr>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '');
  text = _decodeEntities(text);
  return text
      .split('\n')
      .map((line) => line.trim())
      .join('\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

const _namedEntities = {
  'nbsp': ' ',
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'ndash': '–',
  'mdash': '—',
  'hellip': '…',
  'laquo': '«',
  'raquo': '»',
  'ldquo': '“',
  'rdquo': '”',
  'lsquo': '‘',
  'rsquo': '’',
  'bull': '•',
};

String _decodeEntities(String text) =>
    text.replaceAllMapped(RegExp(r'&(#x[0-9a-fA-F]+|#\d+|[a-zA-Z]+);'), (m) {
      final entity = m[1]!;
      if (entity.startsWith('#x') || entity.startsWith('#X')) {
        final code = int.tryParse(entity.substring(2), radix: 16);
        return code == null ? m[0]! : String.fromCharCode(code);
      }
      if (entity.startsWith('#')) {
        final code = int.tryParse(entity.substring(1));
        return code == null ? m[0]! : String.fromCharCode(code);
      }
      return _namedEntities[entity.toLowerCase()] ?? m[0]!;
    });
