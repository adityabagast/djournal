import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../domain/money_snapshot.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/attachments/attachment_providers.dart';
import '../data/card_photo_service.dart';
import '../data/money_repository.dart';
import '../data/receipt_scan_service.dart';
import '../data/wallet_card_repository.dart';
import '../domain/pay_cycle.dart';
import '../domain/wallet_cover.dart';
import 'global_budget_providers.dart';

final moneyRepositoryProvider = Provider(
  (ref) => MoneyRepository(ref.watch(databaseProvider)),
);

final walletCardRepositoryProvider = Provider(
  (ref) => WalletCardRepository(ref.watch(settingsRepositoryProvider)),
);

/// Pindai foto kartu dan cari baris nomornya (ML Kit, di HP).
final cardPhotoServiceProvider = Provider(
  (ref) => CardPhotoService(ref.watch(attachmentRepositoryProvider)),
);

/// Foto, baca, dan simpan struk (ML Kit, di HP).
final receiptScanServiceProvider = Provider(
  (ref) => ReceiptScanService(ref.watch(attachmentRepositoryProvider)),
);

/// Petunjuk tampilan kartu di layar Dompet sudah ditutup.
final walletCardTipHiddenProvider = StreamProvider(
  (ref) => ref.watch(walletCardRepositoryProvider).watchTipHidden(),
);

/// Pengaturan kartu dompet lokal (foto, samaran, sembunyikan saldo).
final walletCardLookProvider =
    StreamProvider.family<WalletCardLook, String>(
      (ref, walletId) =>
          ref.watch(walletCardRepositoryProvider).watchLook(walletId),
    );

final walletsProvider = StreamProvider(
  (ref) => ref.watch(moneyRepositoryProvider).watchWallets(),
);

final categoriesProvider = StreamProvider(
  (ref) => ref.watch(moneyRepositoryProvider).watchCategories(),
);

final transactionsProvider = StreamProvider(
  (ref) => ref.watch(moneyRepositoryProvider).watchTransactions(),
);

final budgetsProvider = StreamProvider(
  (ref) => ref.watch(moneyRepositoryProvider).watchBudgets(),
);

/// Gabungan dompet + kategori + transaksi + budget. Ter-update otomatis
/// setiap ada perubahan di database.
final moneySnapshotProvider = Provider<AsyncValue<MoneySnapshot>>((ref) {
  final payday = ref.watch(paydayProvider).value ?? 1;
  final parts = [
    ref.watch(walletsProvider),
    ref.watch(categoriesProvider),
    ref.watch(transactionsProvider),
    ref.watch(budgetsProvider),
  ];
  for (final p in parts) {
    if (p.hasError) return AsyncValue.error(p.error!, p.stackTrace!);
  }
  final wallets = parts[0].value as List<Wallet>?;
  final categories = parts[1].value as List<Category>?;
  final txs = parts[2].value as List<MoneyTx>?;
  final budgets = parts[3].value as List<Budget>?;
  if (wallets == null || categories == null || txs == null || budgets == null) {
    return const AsyncValue.loading();
  }
  return AsyncValue.data(
    MoneySnapshot(
      wallets: wallets,
      categories: categories,
      transactions: txs,
      budgets: budgets,
      cycle: PayCycle(payday),
    ),
  );
});
