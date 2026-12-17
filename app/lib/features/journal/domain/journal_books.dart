import 'dart:convert';

/// Buku jurnal (rak buku, desain 2027). Tidak ada tabel sendiri: buku sebuah
/// catatan disimpan sebagai tag `buku:<nama>` (ikut sinkron), dan daftar
/// buku + warnanya di setting lokal [booksSettingKey]. Catatan tanpa tag
/// buku masuk buku bawaan "Jurnal Harian".
const bookTagPrefix = 'buku:';

/// Kunci app_settings untuk daftar buku (JSON).
const booksSettingKey = 'journal_books';

/// Warna sampul yang bisa dipilih (`#RRGGBB`). Yang pertama = bawaan.
const bookColors = [
  '#1F5F4E',
  '#8A6A33',
  '#5B3E96',
  '#0E7C7B',
  '#A3401C',
  '#1D4E89',
  '#6B6F2A',
  '#8E3B5E',
];

class JournalBook {
  const JournalBook({required this.name, this.color});

  /// Nama buku; unik tanpa membedakan huruf besar/kecil.
  final String name;

  /// `#RRGGBB`; null = warna sampul bawaan.
  final String? color;

  Map<String, Object?> toJson() => {'name': name, 'color': ?color};

  @override
  bool operator ==(Object other) =>
      other is JournalBook && other.name == name && other.color == color;

  @override
  int get hashCode => Object.hash(name, color);
}

/// Nama buku dari tag catatan; null = Jurnal Harian.
String? bookOfTags(Iterable<String> tags) {
  for (final t in tags) {
    if (t.startsWith(bookTagPrefix)) {
      final name = t.substring(bookTagPrefix.length).trim();
      if (name.isNotEmpty) return name;
    }
  }
  return null;
}

/// Tag yang tampil ke user (tanpa tag buku).
List<String> visibleTags(Iterable<String> tags) => [
  for (final t in tags)
    if (!t.startsWith(bookTagPrefix)) t,
];

/// Tag yang disimpan: tag biasa + tag buku (kalau ada).
List<String> tagsWithBook(Iterable<String> tags, String? book) => [
  ...visibleTags(tags),
  if (book != null && book.trim().isNotEmpty) '$bookTagPrefix${book.trim()}',
];

List<JournalBook> parseBooks(String? json) {
  if (json == null || json.isEmpty) return const [];
  try {
    final list = jsonDecode(json);
    if (list is! List) return const [];
    return [
      for (final m in list)
        if (m is Map && m['name'] is String && (m['name'] as String).isNotEmpty)
          JournalBook(
            name: m['name'] as String,
            color: m['color'] is String ? m['color'] as String : null,
          ),
    ];
  } on FormatException {
    return const [];
  }
}

String encodeBooks(Iterable<JournalBook> books) =>
    jsonEncode([for (final b in books) b.toJson()]);

/// Daftar buku: yang tersimpan dulu, lalu nama dari tag catatan yang belum
/// ada di daftar (mis. dari HP lain lewat sinkron).
List<JournalBook> mergeBooks(
  Iterable<JournalBook> stored,
  Iterable<String?> namesFromEntries,
) {
  final out = <JournalBook>[];
  final seen = <String>{};
  for (final b in [
    ...stored,
    for (final n in namesFromEntries)
      if (n != null) JournalBook(name: n),
  ]) {
    if (seen.add(b.name.toLowerCase())) out.add(b);
  }
  return out;
}

/// Tambah buku baru ke daftar; null kalau nama kosong atau sudah ada.
List<JournalBook>? addBook(List<JournalBook> books, JournalBook book) {
  final name = book.name.trim();
  if (name.isEmpty || name.contains(',')) return null;
  if (books.any((b) => b.name.toLowerCase() == name.toLowerCase())) {
    return null;
  }
  return [...books, JournalBook(name: name, color: book.color)];
}
