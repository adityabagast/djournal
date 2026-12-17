import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/database/app_database.dart';
import '../../../providers.dart';
import '../domain/assets.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';

class BillFormSheet extends ConsumerStatefulWidget {
  const BillFormSheet({super.key, this.existing});

  final Bill? existing;

  static Future<void> open(BuildContext context, {Bill? existing}) {
    return showAppSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BillFormSheet(existing: existing),
    );
  }

  @override
  ConsumerState<BillFormSheet> createState() => _BillFormSheetState();
}

class _BillFormSheetState extends ConsumerState<BillFormSheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 3));
  String? _selectedWalletId;
  String _repeatInterval = 'monthly';
  bool _showTitleError = false;
  bool _showAmountError = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _titleController.text = e.title;
      _amountController.text = thousands(e.amount);
      _selectedDate = DateTime.tryParse(e.dueDate) ?? _selectedDate;
      _selectedWalletId = e.walletId;
      _repeatInterval = e.repeatInterval ?? 'monthly';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final wallets = ref.watch(walletsProvider).value ?? const [];
    final activeWallets = wallets
        .where((w) => !w.isArchived && !isAssetWallet(w))
        .toList();

    // Dompet lama bisa sudah diarsip/dihapus.
    if (_selectedWalletId != null &&
        !activeWallets.any((w) => w.id == _selectedWalletId)) {
      _selectedWalletId = null;
    }
    if (_selectedWalletId == null && activeWallets.isNotEmpty) {
      _selectedWalletId = activeWallets.first.id;
    }

    return SheetScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  _isEdit ? l.billEditTitle : l.billsNew,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (_isEdit)
                IconButton(
                  onPressed: _delete,
                  icon: Icon(Icons.delete_outline, color: c.expense),
                  tooltip: l.billDelete,
                ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          BigAmountField(
            controller: _amountController,
            label: l.amount,
            autofocus: !_isEdit,
            errorText: _showAmountError ? l.amountRequired : null,
            onChanged: (_) {
              if (_showAmountError) setState(() => _showAmountError = false);
            },
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l.billName,
              hintText: l.billNameHint,
              errorText: _showTitleError ? l.nameRequired : null,
            ),
            onChanged: (_) {
              if (_showTitleError) setState(() => _showTitleError = false);
            },
          ),
          const SizedBox(height: AppSpace.md),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l.billDue,
                suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
              ),
              child: Text(
                DateFormat(
                  'd MMMM yyyy',
                  context.localeTag,
                ).format(_selectedDate),
                style: TextStyle(fontSize: AppFontSize.bodyLg, color: c.ink),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Semantics(
            label: l.billRepeat,
            container: true,
            child: PillSegments<String>(
              values: const ['monthly', 'once', 'yearly'],
              labels: [
                l.billRepeatMonthly,
                l.billRepeatOnce,
                l.billRepeatYearly,
              ],
              selected: _repeatInterval,
              onChanged: (v) => setState(() => _repeatInterval = v),
            ),
          ),
          if (activeWallets.isNotEmpty) ...[
            const SizedBox(height: AppSpace.lg),
            Text(
              l.payFrom,
              style: TextStyle(fontSize: AppFontSize.body, color: c.muted),
            ),
            const SizedBox(height: AppSpace.sm),
            Semantics(
              label: l.payFrom,
              container: true,
              child: Wrap(
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: [
                  for (final w in activeWallets)
                    ChoicePill(
                      label: w.name,
                      selected: w.id == _selectedWalletId,
                      onTap: () => setState(() => _selectedWalletId = w.id),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpace.xl),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _save,
              child: Text(_isEdit ? l.save : l.billSchedule),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    // Tagihan yang sudah lama lewat tempo bisa lebih tua dari batas 30 hari;
    // showDatePicker menolak initialDate sebelum firstDate.
    final minDate = DateTime.now().subtract(const Duration(days: 30));
    final maxDate = DateTime.now().add(const Duration(days: 365 * 2));
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: _selectedDate.isBefore(minDate) ? _selectedDate : minDate,
      lastDate: _selectedDate.isAfter(maxDate) ? _selectedDate : maxDate,
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _showTitleError = true);
      return;
    }
    final amount = parseAmount(_amountController.text);
    if (amount <= 0) {
      setState(() => _showAmountError = true);
      return;
    }

    final dueDateStr = toLocalDate(_selectedDate);
    final repo = ref.read(billRepositoryProvider);

    if (_isEdit) {
      await repo.updateBill(
        id: widget.existing!.id,
        title: title,
        amount: amount,
        dueDate: dueDateStr,
        repeatInterval: _repeatInterval,
        walletId: _selectedWalletId,
      );
    } else {
      await repo.createBill(
        title: title,
        amount: amount,
        dueDate: dueDateStr,
        repeatInterval: _repeatInterval,
        walletId: _selectedWalletId,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final e = widget.existing;
    if (e == null) return;
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.billDeleteAsk),
        content: Text(l.billDeleteBody(e.title, rupiah(e.amount))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.expense,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(billRepositoryProvider).deleteBill(e.id);
    if (mounted) Navigator.pop(context);
  }
}
