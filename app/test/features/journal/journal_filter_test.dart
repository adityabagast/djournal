import 'package:djournal/core/format.dart';
import 'package:djournal/core/database/app_database.dart';
import 'package:djournal/features/money/domain/money_snapshot.dart';
import 'package:djournal/features/journal/presentation/journal_screen.dart';
import 'package:djournal/l10n/app_localizations.dart';
import 'package:djournal/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

JournalEntry _entry(String id, String date, String title) {
  final now = DateTime.now().toUtc();
  return JournalEntry(
    id: id,
    createdAt: now,
    updatedAt: now,
    isDirty: false,
    entryDate: date,
    title: title,
  );
}

void main() {
  testWidgets('pilih tanggal di kalender memfilter entri jurnal', (
    tester,
  ) async {
    final now = DateTime.now();
    final entries = [
      _entry('a', toLocalDate(now), 'Entri hari ini'),
      _entry(
        'b',
        toLocalDate(now.subtract(const Duration(days: 20))),
        'Entri lama',
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          journalEntriesProvider.overrideWith((ref) => Stream.value(entries)),
          moneySnapshotProvider.overrideWithValue(
            AsyncValue.data(
              MoneySnapshot(wallets: [], categories: [], transactions: []),
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(body: JournalScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Entri hari ini'), findsOneWidget);
    expect(find.text('Entri lama'), findsOneWidget);

    // HP: tanggal dipilih lewat tombol kalender (hari ini terpilih).
    await tester.tap(find.byTooltip('Pilih tanggal'));
    await tester.pumpAndSettle();
    final ok = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    ).okButtonLabel;
    await tester.tap(find.text(ok));
    await tester.pumpAndSettle();
    expect(find.text('Entri hari ini'), findsOneWidget);
    expect(find.text('Entri lama'), findsNothing);
    expect(find.text('Tampilkan semua'), findsOneWidget);

    await tester.tap(find.text('Tampilkan semua'));
    await tester.pumpAndSettle();
    expect(find.text('Entri lama'), findsOneWidget);
    expect(find.text('Tampilkan semua'), findsNothing);
  });

  testWidgets('entri pada hari yang sama diurutkan descending (jam terbaru di atas)', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = toLocalDate(now);
    final entries = [
      JournalEntry(
        id: '1',
        createdAt: now,
        updatedAt: now,
        isDirty: false,
        entryDate: today,
        entryTime: '08:00',
        title: 'Sarapan Pagi',
      ),
      JournalEntry(
        id: '2',
        createdAt: now,
        updatedAt: now,
        isDirty: false,
        entryDate: today,
        entryTime: '21:00',
        title: 'Makan Malam',
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          journalEntriesProvider.overrideWith((ref) => Stream.value(entries)),
          moneySnapshotProvider.overrideWithValue(
            AsyncValue.data(
              MoneySnapshot(wallets: [], categories: [], transactions: []),
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: JournalScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final malamY = tester.getTopLeft(find.text('Makan Malam')).dy;
    final pagiY = tester.getTopLeft(find.text('Sarapan Pagi')).dy;
    expect(malamY, lessThan(pagiY));
  });
}
