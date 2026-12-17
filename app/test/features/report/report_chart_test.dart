import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:djournal/core/database/app_database.dart';
import 'package:djournal/features/money/domain/money_snapshot.dart';
import 'package:djournal/features/report/presentation/report_charts.dart';
import 'package:djournal/features/report/presentation/report_screen.dart';
import 'package:djournal/features/report/presentation/report_detail_screen.dart';
import 'package:djournal/l10n/app_localizations.dart';
import 'package:djournal/providers.dart';

void main() {
  final catFood = Category(
    id: 'cat-food',
    name: 'Makanan',
    kind: 'expense',
    color: '#E06D53',
    icon: 'makan',
    sortOrder: 1,
    systemKey: 'food',
    isArchived: false,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    isDirty: false,
  );

  final catTransport = Category(
    id: 'cat-transport',
    name: 'Transport',
    kind: 'expense',
    color: '#4A90E2',
    icon: 'mobil',
    sortOrder: 2,
    systemKey: 'transport',
    isArchived: false,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    isDirty: false,
  );

  final walletCash = Wallet(
    id: 'w-cash',
    name: 'Tunai',
    type: 'cash',
    openingBalance: 1000000,
    color: '#1F5F4E',
    sortOrder: 1,
    isArchived: false,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    isDirty: false,
  );

  Widget wrap(Widget child, {List<dynamic> overrides = const []}) {
    return ProviderScope(
      overrides: overrides.cast(),
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('id'),
        home: Scaffold(body: child),
      ),
    );
  }

  group('ExpenseDonutChart', () {
    testWidgets('renders items with percentages and respects hideAmounts', (
      tester,
    ) async {
      final items = [
        CategorySpend(category: catFood, spent: 300000, percentage: 75.0),
        CategorySpend(category: catTransport, spent: 100000, percentage: 25.0),
      ];

      await tester.pumpWidget(
        wrap(
          ExpenseDonutChart(
            items: items,
            totalSpent: 400000,
            hideAmounts: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Memeriksa persentase dan label
      expect(find.text('75.0%'), findsOneWidget);
      expect(find.text('25.0%'), findsOneWidget);
      expect(find.text('Rp 300.000'), findsOneWidget);
      expect(find.text('Rp 100.000'), findsOneWidget);
      expect(find.text('Rp 400.000'), findsOneWidget);

      // Cek privacy mode
      await tester.pumpWidget(
        wrap(
          ExpenseDonutChart(
            items: items,
            totalSpent: 400000,
            hideAmounts: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rp 300.000'), findsNothing);
      expect(find.text('Rp •••••'), findsAtLeastNWidgets(1));
    });

    testWidgets('tap on category selects and updates center info', (
      tester,
    ) async {
      String? selectedId;
      final items = [
        CategorySpend(category: catFood, spent: 300000, percentage: 75.0),
        CategorySpend(category: catTransport, spent: 100000, percentage: 25.0),
      ];

      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return ExpenseDonutChart(
                items: items,
                totalSpent: 400000,
                hideAmounts: false,
                selectedCategoryId: selectedId,
                onSelectCategory: (id) => setState(() => selectedId = id),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Transport row
      await tester.tap(find.text('25.0%'));
      await tester.pumpAndSettle();

      expect(selectedId, 'cat-transport');
    });
  });

  group('WeeklyBarChart', () {
    testWidgets('calculates and renders weekly expenses', (tester) async {
      final now = DateTime(2026, 10, 14);
      final txs = [
        MoneyTx(
          id: 'tx1',
          type: 'expense',
          amount: 50000,
          walletId: 'w-cash',
          categoryId: 'cat-food',
          occurredAt: DateTime(2026, 10, 3, 10, 0),
          localDate: '2026-10-03',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isDirty: false,
        ),
        MoneyTx(
          id: 'tx2',
          type: 'expense',
          amount: 150000,
          walletId: 'w-cash',
          categoryId: 'cat-transport',
          occurredAt: DateTime(2026, 10, 10, 14, 0),
          localDate: '2026-10-10',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isDirty: false,
        ),
      ];

      await tester.pumpWidget(
        wrap(
          WeeklyBarChart(
            monthTransactions: txs,
            start: DateTime(now.year, now.month),
            end: DateTime(now.year, now.month + 1),
            hideAmounts: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('M1'), findsOneWidget);
      expect(find.text('M2'), findsOneWidget);
      expect(find.text('M3'), findsOneWidget);
      expect(find.text('M4'), findsOneWidget);
      expect(find.text('M5'), findsOneWidget);
      expect(find.text('Rp 150.000'), findsAtLeastNWidgets(1));
    });
  });

  group('ReportScreen Integration', () {
    testWidgets('Rincian dari kartu pengeluaran: grafik minggu dan kategori', (
      tester,
    ) async {
      // Laporan dibuka di bulan berjalan: transaksi harus bertanggal hari
      // ini, bukan tanggal tetap, supaya tes tidak gagal saat ganti bulan.
      final now = DateTime.now();
      final today =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';
      final snap = MoneySnapshot(
        wallets: [walletCash],
        categories: [catFood, catTransport],
        transactions: [
          MoneyTx(
            id: 'tx-1',
            type: 'expense',
            amount: 250000,
            walletId: 'w-cash',
            categoryId: 'cat-food',
            occurredAt: now,
            localDate: today,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            isDirty: false,
          ),
        ],
        budgets: const [],
      );

      await tester.pumpWidget(
        wrap(
          const ReportScreen(),
          overrides: [
            moneySnapshotProvider.overrideWithValue(AsyncValue.data(snap)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Kartu pengeluaran membuka Rincian: grafik per minggu dulu.
      await tester.tap(find.text('Rincian'));
      await tester.pumpAndSettle();
      expect(find.text('Pengeluaran per minggu'), findsOneWidget);
      expect(find.byType(WeeklyBarChart), findsOneWidget);

      // Ganti ke Kategori: donat tetap ada.
      await tester.tap(find.text('Kategori'));
      await tester.pumpAndSettle();
      expect(find.text('Pengeluaran per kategori'), findsOneWidget);
      expect(find.byType(ExpenseDonutChart), findsOneWidget);

      Navigator.of(tester.element(find.byType(ReportDetailScreen))).pop();
      await tester.pumpAndSettle();
      final list = find.byType(Scrollable).first;

      // Cek navigasi bulan sebelumnya (di header, gulir ke atas lagi)
      final prevBtn = find.byTooltip('Bulan sebelumnya');
      await tester.scrollUntilVisible(prevBtn, -300, scrollable: list);
      await tester.pumpAndSettle();
      expect(prevBtn, findsOneWidget);
      await tester.tap(prevBtn);
      await tester.pumpAndSettle();

      // Label pindah ke bulan lalu; tombol bulan berikutnya aktif lagi.
      final prev = DateTime(now.year, now.month - 1);
      expect(
        find.text(DateFormat('MMMM y', 'id').format(prev)),
        findsOneWidget,
      );
      final next = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.chevron_right_rounded),
      );
      expect(next.onPressed, isNotNull);
    });
  });
}
