import 'dart:io';

import 'package:djournal/features/money/domain/wallet_cover.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nilai wallets.color dibaca dan ditulis ulang sama', () {
    for (final raw in ['#1F5F4E', 'grad:laut', 'pat:kartu']) {
      expect(WalletCover.parse(raw, 'cash').encode(), raw);
    }
    expect(WalletCover.parse('#1f5f4e', 'cash').key, 'hijau');
    expect(WalletCover.parse('#123456', 'cash').encode(), '#123456');
  });

  test('nilai kosong atau tidak dikenal memakai bawaan jenis dompet', () {
    expect(WalletCover.parse(null, 'bank'), WalletCover.gradient('laut'));
    expect(
      WalletCover.parse('grad:x', 'ewallet'),
      WalletCover.gradient('anggur'),
    );
    expect(WalletCover.parse('', 'cash'), WalletCover.color('hijau'));
    expect(WalletCover.parse('merah', 'other'), WalletCover.color('arang'));
  });

  test('pengaturan kartu lokal: JSON bolak-balik dan nilai dibatasi', () {
    const look = WalletCardLook(
      imagePath: '/data/att_1.jpg',
      zoom: 1.4,
      posY: 0.3,
      text: CardText.balance,
      blur: true,
      blurY: 0.6,
      hideBalance: true,
    );
    expect(WalletCardLook.fromJson(look.toJson()), look);
    final bad = WalletCardLook.fromJson({
      'zoom': 9,
      'posY': -1,
      'text': 'apa',
      'blurY': 2,
      'img': '',
    });
    expect(bad.zoom, WalletCardLook.maxZoom);
    expect(bad.posY, 0);
    expect(bad.text, CardText.full);
    expect(bad.blurY, 0.85);
    expect(bad.imagePath, isNull);
    expect(look.copyWith(clearImage: true).imagePath, isNull);
  });

  test('desain baru disimpan sebagai pat:<nama> dan dikelompokkan', () {
    final all = WalletCover.designGroups.values.expand((k) => k).toList();
    expect(all.toSet(), WalletCover.patternPresets.keys.toSet());
    expect(all.length, all.toSet().length);
    for (final k in all) {
      expect(WalletCover.parse('pat:$k', 'bank').encode(), 'pat:$k');
    }
    expect(WalletCover.hasChip('kartu'), isTrue);
    expect(WalletCover.hasChip('segar'), isFalse);
  });

  test('template disimpan sebagai tpl:<nama> dan berkas logonya ada', () {
    for (final e in WalletCover.templates.entries) {
      expect(
        WalletCover.parse('tpl:${e.key}', 'bank').encode(),
        'tpl:${e.key}',
      );
      final logo = e.value.logo;
      if (logo != null) {
        expect(File(logo).existsSync(), isTrue, reason: logo);
      }
    }
    expect(WalletCover.parse('tpl:x', 'bank'), WalletCover.gradient('laut'));
  });

  test('template dari nama dompet', () {
    String? f(String name, [String type = 'bank']) =>
        WalletCover.templateFor(name, type);
    expect(f('BCA Utama'), 'bca');
    expect(f('Sea Bank'), 'seabank');
    expect(f('Flazz BCA', 'ewallet'), 'flazz');
    expect(f('Mandiri e-money', 'ewallet'), 'emoney');
    expect(f('Shopee Pay', 'ewallet'), 'shopeepay');
    expect(f('DANA', 'ewallet'), 'dana');
    expect(f('Dana Darurat'), isNull);
    expect(f('Fabrikasi'), isNull);
    expect(f('Tabungan'), isNull);
  });

  test('saran desain dari nama dompet, lalu dari jenisnya', () {
    expect(WalletCover.suggestFor('BCA Utama', 'bank'), [
      'kartu',
      'langit',
      'titan',
    ]);
    expect(WalletCover.suggestFor('GoPay', 'ewallet').first, 'segar');
    expect(WalletCover.suggestFor('ShopeePay', 'ewallet').first, 'jingga');
    expect(WalletCover.suggestFor('Tabungan', 'bank'), [
      'kartu',
      'titan',
      'hitam',
    ]);
    // "bri" tidak cocok di tengah kata lain.
    expect(WalletCover.suggestFor('Fabrikasi', 'other').first, 'hitam');
    for (final type in ['cash', 'bank', 'ewallet', 'other']) {
      final s = WalletCover.suggestFor('x', type);
      expect(s, hasLength(3));
      expect(s.every(WalletCover.patternPresets.containsKey), isTrue);
    }
  });
}
