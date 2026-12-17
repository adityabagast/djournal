import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/storage/settings_repository.dart';
import '../data/journal_repository.dart';
import '../domain/journal_books.dart';

final journalRepositoryProvider = Provider(
  (ref) => JournalRepository(ref.watch(databaseProvider)),
);

/// Semua entri jurnal aktif, tanggal terbaru dulu.
final journalEntriesProvider = StreamProvider<List<JournalEntry>>(
  (ref) => ref.watch(journalRepositoryProvider).watchEntries(),
);

/// Buku yang tersimpan di setting lokal [booksSettingKey].
final storedJournalBooksProvider = StreamProvider<List<JournalBook>>(
  (ref) => ref
      .watch(settingsRepositoryProvider)
      .watch(booksSettingKey)
      .map(parseBooks),
);

/// Rak buku: buku tersimpan + buku dari tag catatan (tanpa Jurnal Harian).
final journalBooksProvider = Provider<List<JournalBook>>((ref) {
  final stored = ref.watch(storedJournalBooksProvider).value ?? const [];
  final entries = ref.watch(journalEntriesProvider).value ?? const [];
  return mergeBooks(stored, entries.map(entryBook));
});

/// Simpan buku baru; false kalau nama kosong atau sudah dipakai.
Future<bool> saveNewJournalBook(
  SettingsRepository settings,
  List<JournalBook> books,
  JournalBook book,
) async {
  final next = addBook(books, book);
  if (next == null) return false;
  await settings.set(booksSettingKey, encodeBooks(next));
  return true;
}

/// Buku yang dipilih di rak: null = semua catatan, '' = Jurnal Harian.
class SelectedJournalBook extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? book) => state = book;
}

final selectedJournalBookProvider =
    NotifierProvider<SelectedJournalBook, String?>(SelectedJournalBook.new);
