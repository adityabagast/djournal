import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Urutan tab di dock (desain 2027).
abstract final class AppTab {
  static const home = 0;
  static const money = 1;
  static const journal = 2;
  static const insight = 3;
}

/// Tab yang tampil; layar lain bisa pindah tab lewat [ShellTab.go].
class ShellTab extends Notifier<int> {
  @override
  int build() => AppTab.home;

  void go(int tab) => state = tab;
}

final shellTabProvider = NotifierProvider<ShellTab, int>(ShellTab.new);

/// Segmen layar Uang: Dompet | Anggaran | Riwayat.
enum MoneySegment { wallets, budget, history }

class MoneySegmentNotifier extends Notifier<MoneySegment> {
  @override
  MoneySegment build() => MoneySegment.wallets;

  void set(MoneySegment s) => state = s;
}

final moneySegmentProvider =
    NotifierProvider<MoneySegmentNotifier, MoneySegment>(
      MoneySegmentNotifier.new,
    );
