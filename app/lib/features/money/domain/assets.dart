import '../../../core/database/app_database.dart';

/// Aset dan utang disimpan sebagai baris dompet berjenis `other` dengan
/// warna `asset:<jenis>` (server hanya mengenal 4 jenis dompet). Nilainya
/// = saldo awal, selalu positif; utang dikurangkan dari kekayaan bersih.
enum AssetKind { deposit, fund, gold, other, debt }

const assetPrefix = 'asset:';

bool isAssetWallet(Wallet w) => w.color?.startsWith(assetPrefix) ?? false;

AssetKind assetKindOf(Wallet w) {
  final key = w.color?.substring(assetPrefix.length);
  return AssetKind.values.firstWhere(
    (k) => k.name == key,
    orElse: () => AssetKind.other,
  );
}

String assetColorOf(AssetKind kind) => '$assetPrefix${kind.name}';

/// Nilai bertanda: utang negatif.
int assetSignedValue(Wallet w) => assetKindOf(w) == AssetKind.debt
    ? -w.openingBalance.abs()
    : w.openingBalance;
