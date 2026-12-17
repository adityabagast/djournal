import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/common.dart';
import '../../../providers.dart';
import '../domain/assets.dart';
import 'money_budget_view.dart';

/// Tambah/ubah aset (deposito, reksa dana, emas) atau utang. Nilainya diisi
/// langsung, tanpa transaksi.
class AssetFormSheet extends ConsumerStatefulWidget {
  const AssetFormSheet({super.key, this.existing});

  final Wallet? existing;

  static Future<void> open(BuildContext context, {Wallet? existing}) =>
      showAppSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AssetFormSheet(existing: existing),
      );

  @override
  ConsumerState<AssetFormSheet> createState() => _AssetFormSheetState();
}

class _AssetFormSheetState extends ConsumerState<AssetFormSheet> {
  final _name = TextEditingController();
  final _value = TextEditingController();
  AssetKind _kind = AssetKind.deposit;
  bool _nameError = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _name.text = e.name;
      _kind = assetKindOf(e);
      if (e.openingBalance != 0) _value.text = thousands(e.openingBalance.abs());
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    final repo = ref.read(moneyRepositoryProvider);
    final value = parseAmount(_value.text).abs();
    final e = widget.existing;
    if (e == null) {
      await repo.addWallet(
        name: name,
        type: 'other',
        openingBalance: value,
        color: assetColorOf(_kind),
      );
    } else {
      await repo.updateWallet(
        id: e.id,
        name: name,
        type: 'other',
        openingBalance: value,
      );
      await repo.updateWalletColor(e.id, assetColorOf(_kind));
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final e = widget.existing!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.assetDeleteConfirm(e.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: context.colors.expense,
            ),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(moneyRepositoryProvider).deleteWallet(e.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final c = context.colors;
    return SheetScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        const SheetHandle(),
        const SizedBox(height: AppSpace.lg),
        Text(
          widget.existing == null ? l.assetAdd : l.assetEdit,
          style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpace.lg),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            for (final k in AssetKind.values)
              ChoiceChip(
                avatar: CircleAvatar(
                  radius: 5,
                  backgroundColor: assetKindColor(c, k),
                ),
                label: Text(assetKindLabel(context, k)),
                selected: _kind == k,
                showCheckmark: false,
                onSelected: (_) => setState(() => _kind = k),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        TextField(
          key: const Key('assetName'),
          controller: _name,
          autofocus: widget.existing == null,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) {
            if (_nameError) setState(() => _nameError = false);
          },
          decoration: InputDecoration(
            labelText: l.assetName,
            hintText: l.assetNameHint,
            errorText: _nameError ? l.walletNameRequired : null,
          ),
        ),
        const SizedBox(height: AppSpace.md),
        TextField(
          key: const Key('assetValue'),
          controller: _value,
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsInputFormatter()],
          decoration: InputDecoration(
            labelText: _kind == AssetKind.debt ? l.debtLeft : l.assetValue,
            helperText: l.assetValueHint,
            helperMaxLines: 2,
            prefixText: 'Rp ',
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        FilledButton(onPressed: _save, child: Text(l.save)),
        if (widget.existing != null) ...[
          const SizedBox(height: AppSpace.sm),
          TextButton(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: c.expense),
            child: Text(l.delete),
          ),
        ],
        ],
      ),
    );
  }
}
