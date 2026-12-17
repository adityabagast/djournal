import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../money/domain/assets.dart';
import '../../money/domain/money_snapshot.dart';

/// Misi harian, XP, level, dan lencana. Semuanya dihitung dari transaksi dan
/// catatan jurnal yang sudah ada (tidak disimpan), seperti saldo.
enum Mission { recordAll, frugal, journal }

/// Batas "Jajan di bawah Rp50.000" untuk kategori makan & minum.
const frugalLimit = 50000;

const missionXp = {Mission.recordAll: 20, Mission.frugal: 30, Mission.journal: 20};

enum BadgeKind { streak, frugalWeek, journals, debtFree }

class ProgressBadge {
  const ProgressBadge(this.kind, {required this.earned, this.value = 0});

  final BadgeKind kind;
  final bool earned;

  /// Streak berjalan untuk lencana streak.
  final int value;
}

class Progress {
  const Progress({
    required this.xp,
    required this.today,
    required this.badges,
  });

  final int xp;

  /// Misi hari ini yang sudah selesai.
  final Set<Mission> today;
  final List<ProgressBadge> badges;

  /// Level 1 mulai 0 XP; level L butuh 25 × L × (L − 1) XP (Lv 4 = 300 XP).
  int get level {
    var l = 1;
    while (xpFor(l + 1) <= xp) {
      l++;
    }
    return l;
  }

  static int xpFor(int level) => 25 * level * (level - 1);

  /// 0–1: jarak ke level berikutnya.
  double get levelProgress {
    final from = xpFor(level), to = xpFor(level + 1);
    return (xp - from) / (to - from);
  }

  static Progress of({
    required MoneySnapshot snap,
    required List<JournalEntry> entries,
    required int currentStreak,
    required int longestStreak,
    required DateTime now,
  }) {
    final recorded = <String>{};
    final food = <String, int>{};
    for (final t in snap.transactions) {
      if (t.type == 'transfer') continue;
      recorded.add(t.localDate);
      if (t.type != 'expense' || t.categoryId == null) continue;
      final root = snap.categoryById[snap.rootIdOf(t.categoryId!)];
      if (root?.systemKey == 'food') {
        food[t.localDate] = (food[t.localDate] ?? 0) + t.amount;
      }
    }
    final journaled = {for (final e in entries) e.entryDate};
    bool frugal(String d) =>
        recorded.contains(d) && (food[d] ?? 0) <= frugalLimit;

    var xp = 0;
    for (final d in {...recorded, ...journaled}) {
      if (recorded.contains(d)) xp += missionXp[Mission.recordAll]!;
      if (frugal(d)) xp += missionXp[Mission.frugal]!;
      if (journaled.contains(d)) xp += missionXp[Mission.journal]!;
    }

    final today = toLocalDate(now);
    final done = {
      if (recorded.contains(today)) Mission.recordAll,
      if (frugal(today)) Mission.frugal,
      if (journaled.contains(today)) Mission.journal,
    };

    // Hemat 7 hari berturut-turut, kapan saja.
    final days = recorded.where(frugal).toList()..sort();
    var run = 0, best = 0;
    DateTime? prev;
    for (final d in days) {
      final date = parseLocalDate(d);
      run = prev != null && date.difference(prev).inDays == 1 ? run + 1 : 1;
      if (run > best) best = run;
      prev = date;
    }
    final debts = snap.assets
        .where((a) => assetKindOf(a) == AssetKind.debt)
        .toList();

    return Progress(
      xp: xp,
      today: done,
      badges: [
        ProgressBadge(
          BadgeKind.streak,
          earned: longestStreak >= 7,
          value: currentStreak,
        ),
        ProgressBadge(BadgeKind.frugalWeek, earned: best >= 7),
        ProgressBadge(BadgeKind.journals, earned: entries.length >= 30),
        ProgressBadge(
          BadgeKind.debtFree,
          earned: debts.isNotEmpty && debts.every((d) => d.openingBalance == 0),
        ),
      ],
    );
  }
}
