import 'package:djournal/features/journal/domain/tx_links.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  const day = '2026-11-03';

  test('catatan menyebut transaksi lewat catatan atau nominalnya', () {
    final kopi = fxTx('expense', 28000, day, note: 'Kopi');
    final bensin = fxTx('expense', 50000, day, note: 'Bensin');
    final laptop = fxTx('expense', 1500000, day, note: 'Servis');
    final pindah = fxTx('transfer', 28000, day, to: 'bank', note: 'Kopi');

    expect(
      entryMentionsTx(fxEntry(day, body: 'Pagi ngopi, kopi enak'), kopi),
      isTrue,
    );
    expect(
      entryMentionsTx(fxEntry(day, body: 'habis 28rb tadi'), kopi),
      isTrue,
    );
    expect(entryMentionsTx(fxEntry(day, title: 'Isi 50.000'), bensin), isTrue);
    expect(entryMentionsTx(fxEntry(day, body: 'bayar 1,5jt'), laptop), isTrue);
    // Kata harus utuh, tanggal harus sama, transfer tidak ditautkan.
    expect(entryMentionsTx(fxEntry(day, body: 'kopinya habis'), kopi), isFalse);
    expect(
      entryMentionsTx(fxEntry('2026-11-04', body: 'kopi lagi'), kopi),
      isFalse,
    );
    expect(entryMentionsTx(fxEntry(day, body: 'kopi'), pindah), isFalse);
    expect(entryMentionsTx(fxEntry(day), kopi), isFalse);
  });

  test('daftar dua arah', () {
    final kopi = fxTx('expense', 28000, day, note: 'Kopi');
    final roti = fxTx('expense', 12000, day, note: 'Roti');
    final e = fxEntry(day, body: 'Kopi dan roti 12rb');
    final lain = fxEntry(day, body: 'Hari tenang');
    expect(txForEntry([kopi, roti], e), [kopi, roti]);
    expect(entriesForTx([e, lain], kopi), [e]);
    expect(txForEntry([kopi], lain), isEmpty);
  });
}
