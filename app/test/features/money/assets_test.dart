import 'package:djournal/features/money/domain/assets.dart';
import 'package:djournal/features/money/domain/money_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  test('aset dan utang tersimpan sebagai dompet other bertanda warna', () {
    final emas = fxWallet(
      'g',
      'Emas',
      type: 'other',
      opening: 2000000,
      color: assetColorOf(AssetKind.gold),
    );
    final utang = fxWallet(
      'd',
      'Cicilan',
      type: 'other',
      opening: 750000,
      color: assetColorOf(AssetKind.debt),
    );
    final aneh = fxWallet('x', 'X', type: 'other', color: 'asset:entah');
    final tunai = fxWallet('cash', 'Tunai', opening: 100000);

    expect(assetColorOf(AssetKind.gold), 'asset:gold');
    expect(isAssetWallet(emas), isTrue);
    expect(isAssetWallet(tunai), isFalse);
    expect(assetKindOf(utang), AssetKind.debt);
    expect(assetKindOf(aneh), AssetKind.other);
    expect(assetSignedValue(emas), 2000000);
    expect(assetSignedValue(utang), -750000);

    // Aset tidak ikut daftar dompet maupun total saldo.
    final snap = MoneySnapshot(
      wallets: [tunai, emas, utang],
      categories: const [],
      transactions: const [],
    );
    expect(snap.wallets.map((w) => w.id), ['cash']);
    expect(snap.assets.map((w) => w.id), ['g', 'd']);
    expect(snap.totalBalance, 100000);
  });
}
