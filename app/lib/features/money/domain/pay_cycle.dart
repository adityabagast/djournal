import 'dart:math' as math;

import '../../../core/format.dart';

/// Siklus gajian: budget kategori, target bulanan, jatah aman, dan laporan
/// bulanan dihitung dari tanggal gajian sampai sehari sebelum gajian
/// berikutnya. [payday] 1 = bulan kalender biasa.
///
/// Siklus diberi kunci `YYYY-MM` (sama dengan kunci bulan budget):
/// tanggal gajian ≤ 15 memakai bulan mulainya, > 15 memakai bulan
/// berikutnya (gajian 25 Nov–24 Des = siklus Desember). Kalau tanggal
/// gajian tidak ada di bulan itu, dipakai hari terakhir bulan.
class PayCycle {
  const PayCycle([int payday = 1])
    : payday = payday < 1 ? 1 : (payday > 31 ? 31 : payday);

  final int payday;

  bool get isCalendar => payday == 1;

  /// Tanggal gajian di bulan [month] tahun [year] ([month] boleh meluap).
  DateTime payOn(int year, int month) {
    final first = DateTime(year, month);
    final lastDay = DateTime(first.year, first.month + 1, 0).day;
    return DateTime(first.year, first.month, math.min(payday, lastDay));
  }

  /// Awal siklus yang memuat [date].
  DateTime startOf(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final s = payOn(d.year, d.month);
    return s.isAfter(d) ? payOn(d.year, d.month - 1) : s;
  }

  /// Awal siklus berikutnya (= gajian berikutnya) setelah siklus [start].
  DateTime nextStart(DateTime start) => payOn(start.year, start.month + 1);

  /// Kunci siklus `YYYY-MM` untuk [date].
  String keyOf(DateTime date) {
    final s = startOf(date);
    return toMonthKey(DateTime(s.year, payday <= 15 ? s.month : s.month + 1));
  }

  /// Rentang siklus [key]: tanggal mulai dan tanggal mulai siklus berikutnya
  /// (eksklusif).
  (DateTime, DateTime) rangeOf(String key) {
    final y = int.parse(key.substring(0, 4));
    final m = int.parse(key.substring(5, 7));
    final start = payOn(y, payday <= 15 ? m : m - 1);
    return (start, nextStart(start));
  }

  /// Sama dengan [rangeOf] dalam format tanggal lokal `YYYY-MM-DD`.
  (String, String) localRangeOf(String key) {
    final (a, b) = rangeOf(key);
    return (toLocalDate(a), toLocalDate(b));
  }
}
