// Alur scan struk dari form Catat transaksi. Data karangan.
import 'package:djournal/core/attachments/attachment_repository.dart';
import 'package:djournal/core/database/app_database.dart';
import 'package:djournal/core/format.dart';
import 'package:djournal/core/storage/settings_repository.dart';
import 'package:djournal/core/theme.dart';
import 'package:djournal/features/money/data/money_repository.dart';
import 'package:djournal/features/money/data/receipt_scan_service.dart';
import 'package:djournal/features/money/domain/money_snapshot.dart';
import 'package:djournal/features/money/domain/receipt_parser.dart';
import 'package:djournal/features/money/presentation/receipt_form_widgets.dart';
import 'package:djournal/features/money/presentation/tx_form_screen.dart';
import 'package:djournal/l10n/app_localizations.dart';
import 'package:djournal/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

final _stamp = DateTime(2026);

Wallet _wallet(String id, String name, String type) => Wallet(
  id: id,
  createdAt: _stamp,
  updatedAt: _stamp,
  isDirty: false,
  name: name,
  type: type,
  openingBalance: 500000,
  sortOrder: 0,
  isArchived: false,
);

/// Database dalam memori app: transaksi tersimpan di daftar ini.
class _Money extends Fake implements MoneyRepository {
  final txs = ValueNotifier<List<MoneyTx>>([]);

  @override
  Future<String> saveTransaction({
    String? id,
    required String type,
    required int amount,
    required String walletId,
    String? toWalletId,
    required String? categoryId,
    required String? note,
    required DateTime occurredAt,
  }) async {
    final tx = MoneyTx(
      id: id ?? 'tx${txs.value.length}',
      createdAt: _stamp,
      updatedAt: _stamp,
      isDirty: true,
      type: type,
      amount: amount,
      walletId: walletId,
      categoryId: categoryId,
      note: note,
      occurredAt: occurredAt,
      localDate: toLocalDate(occurredAt),
    );
    txs.value = [...txs.value.where((t) => t.id != tx.id), tx];
    return tx.id;
  }

  @override
  Future<void> deleteTransaction(String id) async =>
      txs.value = txs.value.where((t) => t.id != id).toList();
}

class _Attachments extends Fake implements AttachmentRepository {
  final byTx = <String, String?>{};

  @override
  Future<void> syncTxAttachment(String txId, String? path) async =>
      byTx[txId] = path;

  @override
  Future<Attachment?> getAttachmentForTx(String id) async => null;
}

class _Scanner extends Fake implements ReceiptScanService {
  _Scanner(this.receipts);

  /// Isi struk untuk tiap pengambilan gambar, berurutan.
  final List<List<String>> receipts;
  int taken = 0;
  final discarded = <String>[];

  @override
  bool get canScan => true;

  @override
  Future<String?> capture() async => 'cache/${taken++}.jpg';

  @override
  Future<String?> pick() => capture();

  @override
  Future<List<ReceiptLine>> read(String path) async {
    final i = int.parse(RegExp(r'\d+').firstMatch(path)![0]!);
    return [
      for (final (y, row) in receipts[i].indexed)
        ReceiptLine(row, left: 0, top: y * 40, right: 200, bottom: y * 40 + 24),
    ];
  }

  @override
  Future<String> store(String path) async => 'stored/$path';

  @override
  Future<void> discard(String path) async => discarded.add(path);
}

class _NoSettings extends Fake implements SettingsRepository {
  @override
  Stream<String?> watch(String key) => Stream.value(null);
}

String _today() {
  final n = DateTime.now();
  return '${n.day}/${n.month}/${n.year} 00:01';
}

List<String> _clear() => [
  'Toko Contoh',
  _today(),
  'TOTAL 117.000',
  'TUNAI 120.000',
  'KEMBALI 3.000',
];
List<String> _paidWith(String app) => [
  app,
  'Pembayaran Berhasil',
  'Rp30.000',
  'Kopi Contoh',
  _today(),
];
const _twoTotals = [
  'Dapur Contoh',
  'Total pesanan 64.000',
  'Total bayar 72.000',
  'Metode GoPay',
];
const _blurry = ['x'];

void main() {
  late _Money money;
  late _Attachments attachments;
  late _Scanner scanner;

  setUpAll(initializeDateFormatting);

  /// Termasuk jeda layar "Membaca struk" sebelum menutup sendiri.
  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester,
    List<List<String>> receipts, {
    String? shared,
  }) async {
    tester.view
      ..physicalSize = const Size(400, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    money = _Money();
    attachments = _Attachments();
    scanner = _Scanner(receipts);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          moneyRepositoryProvider.overrideWithValue(money),
          attachmentRepositoryProvider.overrideWithValue(attachments),
          receiptScanServiceProvider.overrideWithValue(scanner),
          settingsRepositoryProvider.overrideWithValue(_NoSettings()),
          moneySnapshotProvider.overrideWith((ref) {
            money.txs.addListener(ref.invalidateSelf);
            ref.onDispose(() => money.txs.removeListener(ref.invalidateSelf));
            return AsyncValue.data(
              MoneySnapshot(
                wallets: [
                  _wallet('a', 'Tunai', 'cash'),
                  _wallet('b', 'GoPay', 'ewallet'),
                ],
                categories: const [],
                transactions: money.txs.value,
              ),
            );
          }),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          locale: const Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    TxFormScreen.open(context, sharedReceipt: shared),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  Future<void> scan(WidgetTester tester) async {
    await tap(tester, 'Scan struk');
    await tap(tester, 'Foto struk');
  }

  testWidgets('total jelas: langsung tersimpan dengan fotonya', (tester) async {
    await open(tester, [_clear()]);
    await scan(tester);

    expect(find.text('Transaksi tersimpan'), findsOneWidget);
    final tx = money.txs.value.single;
    expect(tx.amount, 117000);
    expect(tx.type, 'expense');
    expect(tx.note, 'Toko Contoh');
    expect(attachments.byTx[tx.id], 'stored/cache/0.jpg');

    await tap(tester, 'Selesai');
    expect(find.text('buka'), findsOneWidget);
  });

  testWidgets('Urungkan menghapus transaksi dan kembali ke form', (
    tester,
  ) async {
    await open(tester, [_clear()]);
    await scan(tester);
    await tap(tester, 'Urungkan');

    expect(money.txs.value, isEmpty);
    expect(find.byType(ReceiptScanCard), findsOneWidget);
  });

  testWidgets('Ubah membuka transaksi yang sama, tidak membuat yang baru', (
    tester,
  ) async {
    await open(tester, [_clear()]);
    await scan(tester);
    await tap(tester, 'Ubah');

    expect(find.byType(ReceiptScanCard), findsNothing);
    expect(find.widgetWithText(TextField, 'Toko Contoh'), findsOneWidget);
    await tap(tester, 'Simpan transaksi');
    expect(money.txs.value, hasLength(1));
  });

  testWidgets('dua total: tidak tersimpan sampai user memilih', (tester) async {
    await open(tester, [_twoTotals]);
    await scan(tester);

    expect(money.txs.value, isEmpty);
    expect(find.text('Belum tersimpan'), findsOneWidget);
    await tap(tester, 'Rp 64.000');
    await tap(tester, 'Simpan transaksi');

    final tx = money.txs.value.single;
    expect(tx.amount, 64000);
    expect(attachments.byTx[tx.id], 'stored/cache/0.jpg');
  });

  testWidgets('dompet belum ada: tidak tersimpan sampai user memilih', (
    tester,
  ) async {
    await open(tester, [_paidWith('SeaBank')]);
    await scan(tester);

    expect(money.txs.value, isEmpty);
    expect(find.textContaining('SeaBank'), findsOneWidget);
    await tap(tester, 'Simpan transaksi');
    expect(money.txs.value, isEmpty);
    expect(find.textContaining('Pilih dulu'), findsOneWidget);

    await tap(tester, 'GoPay');
    expect(find.textContaining('SeaBank'), findsNothing);
    await tap(tester, 'Simpan transaksi');
    expect(money.txs.value.single.walletId, 'b');
  });

  testWidgets('dompet dikenali: langsung tersimpan ke dompet itu', (
    tester,
  ) async {
    await open(tester, [_paidWith('GoPay')]);
    await scan(tester);
    expect(money.txs.value.single.walletId, 'b');
  });

  testWidgets('tidak terbaca lalu foto ulang', (tester) async {
    await open(tester, [_blurry, _clear()]);
    await scan(tester);
    expect(find.text('Struknya belum terbaca'), findsOneWidget);
    await tap(tester, 'Foto ulang');

    expect(money.txs.value.single.amount, 117000);
    expect(scanner.discarded, ['cache/0.jpg']);
  });

  testWidgets('tidak terbaca lalu isi sendiri: foto tetap terlampir', (
    tester,
  ) async {
    await open(tester, [_blurry]);
    await scan(tester);
    await tap(tester, 'Isi sendiri');
    await tap(tester, '5');
    await tap(tester, '000');
    await tap(tester, 'Selesai');
    await tap(tester, 'Simpan transaksi');

    final tx = money.txs.value.single;
    expect(tx.amount, 5000);
    expect(attachments.byTx[tx.id], 'stored/cache/0.jpg');
  });

  testWidgets('struk yang sama ditanya dulu sebelum dicatat lagi', (
    tester,
  ) async {
    await open(tester, [_clear(), _clear(), _clear()]);
    await scan(tester);
    await tap(tester, 'Scan struk lain');
    await tap(tester, 'Foto struk');
    expect(find.text('Struk ini sudah dicatat'), findsOneWidget);
    await tap(tester, 'Jangan catat lagi');
    expect(money.txs.value, hasLength(1));

    await scan(tester);
    await tap(tester, 'Tetap catat');
    expect(money.txs.value, hasLength(2));
  });

  testWidgets('form yang sudah diisi tidak disimpan otomatis', (tester) async {
    await open(tester, [_clear()]);
    await tester.enterText(find.byType(TextField), 'Belanja bareng');
    await tester.pumpAndSettle();
    await scan(tester);

    expect(money.txs.value, isEmpty);
    expect(find.widgetWithText(TextField, 'Belanja bareng'), findsOneWidget);
    await tap(tester, 'Simpan transaksi');
    expect(money.txs.value.single.amount, 117000);
  });

  testWidgets('gambar dari Bagikan langsung dibaca', (tester) async {
    await open(tester, [_clear()], shared: 'cache/0.jpg');
    expect(money.txs.value.single.amount, 117000);
    await tap(tester, 'Urungkan');
    expect(money.txs.value, isEmpty);
    expect(find.text('buka'), findsOneWidget);
  });
}
