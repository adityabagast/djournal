import 'package:djournal/core/database/app_database.dart';
import 'package:djournal/core/storage/settings_repository.dart';
import 'package:djournal/core/theme.dart';
import 'package:djournal/features/money/domain/money_snapshot.dart';
import 'package:djournal/features/money/presentation/wallet_cards_screen.dart';
import 'package:djournal/l10n/app_localizations.dart';
import 'package:djournal/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Wallet _wallet(
  String id,
  String name,
  String type,
  int order, {
  String? color,
}) => Wallet(
  id: id,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  isDirty: false,
  name: name,
  type: type,
  openingBalance: 100000 * (order + 1),
  color: color,
  sortOrder: order,
  isArchived: false,
);

/// Pengaturan kosong tanpa database (tanpa timer drift di tes).
class _NoSettings implements SettingsRepository {
  @override
  Stream<String?> watch(String key) => Stream.value(null);

  @override
  Future<void> set(String key, String value) async {}

  @override
  Future<void> remove(String key) async {}
}

void main() {
  testWidgets('ketuk kartu membuka aktivitas, ketuk lagi menutup', (
    tester,
  ) async {
    final snap = MoneySnapshot(
      wallets: [
        _wallet('a', 'Tunai', 'cash', 0),
        _wallet('b', 'Bank Contoh', 'bank', 1, color: 'pat:kartu'),
        _wallet('c', 'Dompet Digital', 'ewallet', 2, color: 'grad:laut'),
      ],
      categories: const [],
      transactions: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          moneySnapshotProvider.overrideWithValue(AsyncValue.data(snap)),
          settingsRepositoryProvider.overrideWithValue(_NoSettings()),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          locale: const Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const WalletCardsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total saldo 3 dompet aktif'), findsOneWidget);
    expect(find.text('Rp 600.000'), findsOneWidget);
    expect(find.text('Aktivitas Bank Contoh'), findsNothing);

    // Ketuk bagian kartu yang tidak tertutup kartu di depannya.
    final card = tester.getRect(
      find.bySemanticsLabel(RegExp('^Buka aktivitas Bank Contoh')),
    );
    await tester.tapAt(card.topLeft + const Offset(40, 20));
    await tester.pumpAndSettle();
    expect(find.text('Aktivitas Bank Contoh'), findsOneWidget);
    expect(find.text('Belum ada transaksi di dompet ini.'), findsOneWidget);

    await tester.tap(find.byTooltip('Tutup aktivitas Bank Contoh'));
    await tester.pumpAndSettle();
    expect(find.text('Aktivitas Bank Contoh'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
