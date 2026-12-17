import 'package:djournal/features/journal/domain/journal_books.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tag buku dibaca, disembunyikan, dan ditulis ulang', () {
    const tags = ['liburan', 'buku:Perjalanan', 'kopi'];
    expect(bookOfTags(tags), 'Perjalanan');
    expect(bookOfTags(['kopi']), isNull);
    expect(bookOfTags(['buku:  ']), isNull);
    expect(visibleTags(tags), ['liburan', 'kopi']);
    expect(tagsWithBook(tags, 'Kerja'), ['liburan', 'kopi', 'buku:Kerja']);
    expect(tagsWithBook(tags, null), ['liburan', 'kopi']);
    expect(tagsWithBook(tags, ' '), ['liburan', 'kopi']);
  });

  test('daftar buku: JSON bolak-balik, rusak jadi kosong', () {
    const books = [
      JournalBook(name: 'Perjalanan', color: '#1D4E89'),
      JournalBook(name: 'Kerja'),
    ];
    expect(parseBooks(encodeBooks(books)), books);
    expect(parseBooks(null), isEmpty);
    expect(parseBooks('{rusak'), isEmpty);
    expect(parseBooks('{"name":"x"}'), isEmpty);
    expect(parseBooks('[{"name":""},{"color":"#000000"}]'), isEmpty);
  });

  test('gabung buku tersimpan dengan nama dari catatan', () {
    final merged = mergeBooks(
      const [JournalBook(name: 'Kerja', color: '#8A6A33')],
      ['kerja', null, 'Perjalanan', 'Perjalanan'],
    );
    expect(merged, const [
      JournalBook(name: 'Kerja', color: '#8A6A33'),
      JournalBook(name: 'Perjalanan'),
    ]);
  });

  test('tambah buku menolak nama kosong, berkoma, atau kembar', () {
    const books = [JournalBook(name: 'Kerja')];
    expect(addBook(books, const JournalBook(name: '  ')), isNull);
    expect(addBook(books, const JournalBook(name: 'a,b')), isNull);
    expect(addBook(books, const JournalBook(name: 'KERJA')), isNull);
    expect(
      addBook(books, const JournalBook(name: ' Resep ', color: '#5B3E96')),
      const [
        JournalBook(name: 'Kerja'),
        JournalBook(name: 'Resep', color: '#5B3E96'),
      ],
    );
  });
}
