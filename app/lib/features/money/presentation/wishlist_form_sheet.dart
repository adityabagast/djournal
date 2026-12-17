import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/database/app_database.dart';
import '../../../providers.dart';
import '../domain/assets.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../domain/money_calendar.dart';

class WishlistFormSheet extends ConsumerStatefulWidget {
  const WishlistFormSheet({super.key, this.existing});

  final Wishlist? existing;

  static Future<void> open(BuildContext context, {Wishlist? existing}) {
    return showAppSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => WishlistFormSheet(existing: existing),
    );
  }

  @override
  ConsumerState<WishlistFormSheet> createState() => _WishlistFormSheetState();
}

class _WishlistFormSheetState extends ConsumerState<WishlistFormSheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  int _selectedMonths = 12;
  String? _selectedWalletId;
  bool _showTitleError = false;
  bool _showAmountError = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _titleController.text = e.title;
      _amountController.text = thousands(e.targetAmount);
      _selectedMonths = e.targetMonths;
      _selectedWalletId = e.walletId;
      _notesController.text = e.notes ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int get _parsedAmount => parseAmount(_amountController.text);

  int get _monthlyEstimate {
    if (_selectedMonths <= 0 || _parsedAmount <= 0) return 0;
    return (_parsedAmount / _selectedMonths).round();
  }

  /// Perkiraan per minggu (52 minggu setahun).
  int get _weeklyEstimate {
    if (_selectedMonths <= 0 || _parsedAmount <= 0) return 0;
    return (_parsedAmount * 12 / (_selectedMonths * 52)).round();
  }

  static const _presetMonths = [3, 6, 12];
  static const _moreMonths = [1, 2, 9, 18, 24, 36, 48, 60];

  Future<void> _pickMonths() async {
    final l = context.l10n;
    final picked = await showAppSheet<int>(
      context: context,
      builder: (ctx) => SheetScroll(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: AppSpace.md),
            Text(l.targetWithin, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: AppSpace.md),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final m in _moreMonths)
                  ChoicePill(
                    label: l.monthsShort(m),
                    selected: m == _selectedMonths,
                    onTap: () => Navigator.pop(ctx, m),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _selectedMonths = picked);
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
    final custom = !_presetMonths.contains(_selectedMonths);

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
                  _isEdit ? l.targetEdit : l.targetNew,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (_isEdit)
                IconButton(
                  onPressed: _delete,
                  icon: Icon(Icons.delete_outline, color: c.expense),
                  tooltip: l.targetDelete,
                ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          BigAmountField(
            controller: _amountController,
            label: l.amount,
            autofocus: !_isEdit,
            errorText: _showAmountError ? l.amountRequired : null,
            onChanged: (_) => setState(() => _showAmountError = false),
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l.targetName,
              hintText: l.targetNameHint,
              errorText: _showTitleError ? l.nameRequired : null,
            ),
            onChanged: (_) {
              if (_showTitleError) setState(() => _showTitleError = false);
            },
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            l.targetWithin,
            style: TextStyle(fontSize: AppFontSize.body, color: c.muted),
          ),
          const SizedBox(height: AppSpace.sm),
          Semantics(
            label: l.targetWithin,
            container: true,
            child: PillSegments<int>(
              values: const [..._presetMonths, -1],
              labels: [
                for (final m in _presetMonths) l.monthsShort(m),
                custom ? l.monthsShort(_selectedMonths) : l.choose,
              ],
              selected: custom ? -1 : _selectedMonths,
              onChanged: (v) =>
                  v == -1 ? _pickMonths() : setState(() => _selectedMonths = v),
            ),
          ),
          if (_parsedAmount > 0) ...[
            const SizedBox(height: AppSpace.md),
            Container(
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.targetPerMonth(rupiah(_monthlyEstimate)),
                    style: TextStyle(
                      fontSize: AppFontSize.bodyLg,
                      fontWeight: FontWeight.w600,
                      color: c.onPrimarySoft,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    l.targetPerWeek('Rp${shortAmount(_weeklyEstimate)}'),
                    style: TextStyle(
                      fontSize: AppFontSize.body,
                      color: c.onPrimarySoft,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (activeWallets.length > 1) ...[
            const SizedBox(height: AppSpace.lg),
            Text(
              l.saveIn,
              style: TextStyle(fontSize: AppFontSize.body, color: c.muted),
            ),
            const SizedBox(height: AppSpace.sm),
            Semantics(
              label: l.saveIn,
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
              child: Text(_isEdit ? l.save : l.targetAdd),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _showTitleError = true);
      return;
    }
    final amount = _parsedAmount;
    if (amount <= 0) {
      setState(() => _showAmountError = true);
      return;
    }

    final repo = ref.read(wishlistRepositoryProvider);
    if (_isEdit) {
      await repo.updateWishlist(
        id: widget.existing!.id,
        title: title,
        targetAmount: amount,
        targetMonths: _selectedMonths,
        walletId: _selectedWalletId,
        notes: _notesController.text.trim(),
      );
    } else {
      await repo.createWishlist(
        title: title,
        targetAmount: amount,
        targetMonths: _selectedMonths,
        walletId: _selectedWalletId,
        notes: _notesController.text.trim(),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final e = widget.existing;
    if (e == null) return;
    await ref.read(wishlistRepositoryProvider).deleteWishlist(e.id);
    if (mounted) Navigator.pop(context);
  }
}
