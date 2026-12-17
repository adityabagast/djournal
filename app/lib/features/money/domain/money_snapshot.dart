import '../../../core/database/app_database.dart';
import 'assets.dart';
import 'pay_cycle.dart';

/// Semua data keuangan dalam satu objek domain, plus perhitungan turunannya.
/// Saldo tidak pernah disimpan: selalu dihitung dari transaksi
/// (docs/data-model.md §4.1).
class MoneySnapshot {
  /// [wallets] dan [categories] berisi semua baris yang belum dihapus,
  /// termasuk yang diarsipkan/disembunyikan; snapshot memisahkannya sendiri.
  MoneySnapshot({
    required List<Wallet> wallets,
    required List<Category> categories,
    required this.transactions,
    this.budgets = const [],
    this.cycle = const PayCycle(),
  }) : wallets = wallets
           .where((w) => !w.isArchived && !isAssetWallet(w))
           .toList(),
       archivedWallets = wallets
           .where((w) => w.isArchived && !isAssetWallet(w))
           .toList(),
       assets = wallets
           .where((w) => !w.isArchived && isAssetWallet(w))
           .toList(),
       categories = _roots(categories).where((c) => !c.isArchived).toList(),
       hiddenCategories = _roots(categories)
           .where((c) => c.isArchived)
           .toList(),
       walletById = {for (final w in wallets) w.id: w},
       categoryById = {for (final c in categories) c.id: c},
       _children = _groupChildren(categories);

  /// Kategori utama. Subkategori yang induknya sudah tidak ada ikut dianggap
  /// kategori utama supaya transaksinya tetap terlihat.
  static Iterable<Category> _roots(List<Category> all) {
    final ids = {for (final c in all) c.id};
    return all.where((c) => c.parentId == null || !ids.contains(c.parentId));
  }

  static Map<String, List<Category>> _groupChildren(List<Category> all) {
    final ids = {for (final c in all) c.id};
    final map = <String, List<Category>>{};
    for (final c in all) {
      if (c.parentId case final p? when ids.contains(p)) {
        (map[p] ??= []).add(c);
      }
    }
    return map;
  }

  final Map<String, List<Category>> _children;

  /// Dompet aktif: tampil di daftar, pilihan dompet, dan total saldo.
  final List<Wallet> wallets;

  /// Dompet arsip: disembunyikan, tapi transaksinya tetap ada di riwayat
  /// dan laporan.
  final List<Wallet> archivedWallets;

  /// Aset dan utang di luar dompet (deposito, reksa dana, emas, cicilan):
  /// hanya dihitung di kekayaan bersih, tidak muncul di pilihan dompet.
  final List<Wallet> assets;

  /// Total saldo dompet + aset − utang.
  int get netWorth =>
      totalBalance + assets.fold(0, (sum, a) => sum + assetSignedValue(a));

  /// Kategori utama yang tampil di form catat transaksi, urut sesuai pilihan
  /// user. Subkategori ada di [childrenOf].
  final List<Category> categories;

  /// Kategori utama yang disembunyikan dari form; transaksi lamanya tetap
  /// memakai kategori ini, jadi tetap ada di laporan.
  final List<Category> hiddenCategories;

  /// Semua kategori utama (budget dan laporan dihitung per kategori utama).
  List<Category> get allCategories => [...categories, ...hiddenCategories];

  /// Subkategori [parentId], urut sesuai pilihan user.
  List<Category> childrenOf(String parentId, {bool includeHidden = false}) => [
    for (final c in _children[parentId] ?? const <Category>[])
      if (includeHidden || !c.isArchived) c,
  ];

  /// Induk kategori [c], atau null kalau [c] kategori utama.
  Category? parentOf(Category c) =>
      c.parentId == null ? null : categoryById[c.parentId];

  /// Id kategori utama untuk [categoryId] (dirinya sendiri kalau sudah utama).
  String rootIdOf(String categoryId) {
    final c = categoryById[categoryId];
    return c == null ? categoryId : (parentOf(c)?.id ?? c.id);
  }

  final List<Budget> budgets;

  /// Siklus gajian untuk budget, target bulanan, dan laporan bulanan.
  /// Kalender keuangan tetap memakai bulan kalender ([inMonth]).
  final PayCycle cycle;

  /// Terbaru dulu.
  final List<MoneyTx> transactions;

  final Map<String, Wallet> walletById;
  final Map<String, Category> categoryById;

  int balanceOf(String walletId) {
    final w = walletById[walletId];
    var total = w?.openingBalance ?? 0;
    for (final t in transactions) {
      switch (t.type) {
        case 'income' when t.walletId == walletId:
          total += t.amount;
        case 'expense' when t.walletId == walletId:
          total -= t.amount;
        case 'transfer':
          if (t.walletId == walletId) total -= t.amount;
          if (t.toWalletId == walletId) total += t.amount;
      }
    }
    return total;
  }

  int get totalBalance => wallets.fold(0, (sum, w) => sum + balanceOf(w.id));

  Iterable<MoneyTx> onDate(String localDate) =>
      transactions.where((t) => t.localDate == localDate);

  /// Transaksi di bulan kalender [monthKey].
  Iterable<MoneyTx> inMonth(String monthKey) =>
      transactions.where((t) => t.localDate.startsWith(monthKey));

  /// Kunci siklus gajian (`YYYY-MM`) untuk [date].
  String periodKeyOf(DateTime date) => cycle.keyOf(date);

  /// Transaksi di siklus gajian [periodKey]; sama dengan [inMonth] kalau
  /// gajian tanggal 1.
  Iterable<MoneyTx> inPeriod(String periodKey) {
    if (cycle.isCalendar) return inMonth(periodKey);
    final (from, to) = cycle.localRangeOf(periodKey);
    return transactions.where(
      (t) => t.localDate.compareTo(from) >= 0 && t.localDate.compareTo(to) < 0,
    );
  }

  static int sumOf(Iterable<MoneyTx> txs, String type) =>
      txs.where((t) => t.type == type).fold(0, (s, t) => s + t.amount);

  /// Budget yang berlaku untuk siklus [monthKey] = baris dengan start_month
  /// terbesar yang ≤ bulan itu (docs/data-model.md §4.4). 0 = tanpa budget.
  int budgetFor(String categoryId, String monthKey) {
    Budget? best;
    for (final b in budgets) {
      if (b.categoryId != categoryId || b.startMonth.compareTo(monthKey) > 0) {
        continue;
      }
      if (best == null || b.startMonth.compareTo(best.startMonth) > 0) best = b;
    }
    return best?.amount ?? 0;
  }

  int totalBudget(String monthKey) => allCategories
      .where((c) => c.kind == 'expense')
      .fold(0, (sum, c) => sum + budgetFor(c.id, monthKey));

  /// Pengeluaran [categoryId] di siklus itu, termasuk subkategorinya.
  int spentIn(String categoryId, String monthKey) => inPeriod(monthKey)
      .where(
        (t) =>
            t.type == 'expense' &&
            t.categoryId != null &&
            (t.categoryId == categoryId ||
                categoryById[t.categoryId]?.parentId == categoryId),
      )
      .fold(0, (s, t) => s + t.amount);

  /// Total pengeluaran per kategori utama (subkategori digabung ke
  /// induknya), terbesar dulu.
  List<(Category, int)> expenseByCategory(String monthKey) {
    final totals = <String, int>{};
    for (final t in inPeriod(monthKey)) {
      if (t.type != 'expense' || t.categoryId == null) continue;
      final id = rootIdOf(t.categoryId!);
      totals[id] = (totals[id] ?? 0) + t.amount;
    }
    final rows = [
      for (final e in totals.entries)
        if (categoryById[e.key] case final c?) (c, e.value),
    ];
    rows.sort((a, b) => b.$2.compareTo(a.$2));
    return rows;
  }
}
