import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format.dart';
import '../../../../core/theme.dart';
import '../../../money/domain/money_snapshot.dart';
import '../../../../providers.dart';
import '../../../../core/tokens.dart';

class BudgetWarningBanner extends ConsumerWidget {
  const BudgetWarningBanner({
    super.key,
    required this.snapshot,
    required this.now,
  });

  final MoneySnapshot snapshot;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final unpaidBills = ref.watch(unpaidBillsProvider).value ?? const [];
    final hide = ref.watch(hideAmountsProvider).value ?? false;

    // Cek peringatan tagihan jatuh tempo (H-2 atau lewat tempo)
    final todayStr = toLocalDate(now);
    final urgentBills = unpaidBills.where((b) {
      final due = DateTime.tryParse(b.dueDate);
      if (due == null) return false;
      final diff = due
          .difference(DateTime(now.year, now.month, now.day))
          .inDays;
      return diff <= 2;
    }).toList();

    if (urgentBills.isNotEmpty) {
      final bill = urgentBills.first;
      final overdue = bill.dueDate.compareTo(todayStr) < 0;
      final when = overdue
          ? 'sudah lewat jatuh tempo'
          : bill.dueDate == todayStr
          ? 'jatuh tempo HARI INI'
          : 'segera jatuh tempo';
      return Container(
        margin: const EdgeInsets.only(bottom: AppSpace.lg),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        decoration: BoxDecoration(
          color: context.colors.isDark
              ? const Color(0xFF381A1A)
              : const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: context.colors.expense.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('⚡ ', style: TextStyle(fontSize: AppFontSize.heading)),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    overdue
                        ? 'Tagihan Lewat Jatuh Tempo!'
                        : 'Tagihan Segera Jatuh Tempo!',
                    style: t.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.colors.expense,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    '${bill.title} (${rupiah(bill.amount, hide: hide)}) $when.',
                    style: t.bodySmall?.copyWith(color: context.colors.expense),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Peringatan jatah harian ada di kartu Jatah aman hari ini.
    return const SizedBox.shrink();
  }
}
