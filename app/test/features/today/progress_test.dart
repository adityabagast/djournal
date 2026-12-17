import 'package:djournal/core/database/app_database.dart';
import 'package:djournal/features/money/domain/assets.dart';
import 'package:djournal/features/money/domain/money_snapshot.dart';
import 'package:djournal/features/today/domain/progress.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

MoneySnapshot _snap(List<MoneyTx> txs, {List<Wallet> assets = const []}) =>
    MoneySnapshot(
      wallets: [fxWallet('cash', 'Tunai'), ...assets],
      categories: [
        fxCategory('food', 'Makan', systemKey: 'food'),
        fxCategory('kopi', 'Kopi', parent: 'food'),
        fxCategory('other', 'Lainnya', systemKey: 'other'),
      ],
      transactions: txs,
    );

Progress _of(
  MoneySnapshot snap, {
  List<JournalEntry> entries = const [],
  int streak = 0,
  int longest = 0,
  DateTime? now,
}) => Progress.of(
  snap: snap,
  entries: entries,
  currentStreak: streak,
  longestStreak: longest,
  now: now ?? DateTime(2026, 11, 10, 20),
);

bool _earned(Progress p, BadgeKind kind) =>
    p.badges.firstWhere((b) => b.kind == kind).earned;

void main() {
  test('level dari XP', () {
    expect(Progress.xpFor(1), 0);
    expect(Progress.xpFor(2), 50);
    expect(Progress.xpFor(4), 300);
    const p = Progress(xp: 300, today: {}, badges: []);
    expect(p.level, 4);
    const q = Progress(xp: 75, today: {}, badges: []);
    expect(q.level, 2);
    expect(q.levelProgress, closeTo(0.25, 1e-9));
  });

  test('misi hari ini dan XP per hari', () {
    const today = '2026-11-10';
    final p = _of(
      _snap([
        // Makan (termasuk subkategori) 45rb: masih hemat.
        fxTx('expense', 30000, today, category: 'food'),
        fxTx('expense', 15000, today, category: 'kopi'),
        // Kemarin boros, transfer tidak dihitung.
        fxTx('expense', 80000, '2026-11-09', category: 'food'),
        fxTx('transfer', 1000, '2026-11-08', to: 'cash'),
      ]),
      entries: [fxEntry(today, body: 'Hari baik')],
    );
    expect(p.today, {Mission.recordAll, Mission.frugal, Mission.journal});
    // Hari ini 20 + 30 + 20, kemarin 20.
    expect(p.xp, 90);

    final boros = _of(
      _snap([fxTx('expense', frugalLimit + 1, '2026-11-10', category: 'food')]),
    );
    expect(boros.today, {Mission.recordAll});
  });

  test('lencana', () {
    final week = [
      for (var d = 1; d <= 7; d++)
        fxTx('expense', 10000, '2026-11-0$d', category: 'other'),
    ];
    final paid = fxWallet(
      'd',
      'Cicilan',
      type: 'other',
      color: assetColorOf(AssetKind.debt),
    );
    final p = _of(
      _snap(week, assets: [paid]),
      entries: [for (var i = 0; i < 30; i++) fxEntry('2026-10-01')],
      streak: 3,
      longest: 7,
    );
    expect(_earned(p, BadgeKind.streak), isTrue);
    expect(p.badges.first.value, 3);
    expect(_earned(p, BadgeKind.frugalWeek), isTrue);
    expect(_earned(p, BadgeKind.journals), isTrue);
    expect(_earned(p, BadgeKind.debtFree), isTrue);

    // Hari bolong memutus "hemat 7 hari"; tanpa utang tidak ada lencana.
    final gap = _of(
      _snap(week.where((t) => t.localDate != '2026-11-04').toList()),
    );
    expect(_earned(gap, BadgeKind.frugalWeek), isFalse);
    expect(_earned(gap, BadgeKind.debtFree), isFalse);
    expect(_earned(gap, BadgeKind.streak), isFalse);
  });
}
