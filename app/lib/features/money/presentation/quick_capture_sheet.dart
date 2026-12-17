import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../providers.dart';
import '../../journal/presentation/voice/voice_record_sheet.dart';
import '../domain/money_snapshot.dart';
import '../domain/quick_capture.dart';
import '../domain/tx_suggestions.dart';
import 'money_widgets.dart';
import 'tx_draft_sheet.dart';
import 'tx_form_screen.dart';

/// Ke mana setelah lembar ditutup.
enum _Exit { fullForm, scan }

/// Catat cepat (R.2): ketik bebas seperti chat, satu baris satu transaksi.
class QuickCaptureSheet extends ConsumerStatefulWidget {
  const QuickCaptureSheet({
    super.key,
    this.initialText = '',
    this.initialType = 'expense',
  });

  final String initialText;

  /// expense | income | transfer
  final String initialType;

  static Future<void> open(
    BuildContext context, {
    String text = '',
    String type = 'expense',
  }) async {
    final exit = await showAppSheet<(_Exit, String)>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => QuickCaptureSheet(initialText: text, initialType: type),
    );
    if (!context.mounted || exit == null) return;
    switch (exit.$1) {
      case _Exit.fullForm:
        await TxFormScreen.open(context, initialType: exit.$2);
      case _Exit.scan:
        await TxFormScreen.open(context, startScan: true);
    }
  }

  @override
  ConsumerState<QuickCaptureSheet> createState() => _QuickCaptureSheetState();
}

class _QuickCaptureSheetState extends ConsumerState<QuickCaptureSheet> {
  late final _text = TextEditingController(text: widget.initialText);
  final _focus = FocusNode();
  late String _type = widget.initialType;
  bool _yesterday = false;
  bool _saving = false;

  /// Baris yang diubah lewat lembar detail, menurut kuncinya.
  final _edits = <String, QuickLine>{};
  final _removed = <String>{};

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<QuickLine> _lines(MoneySnapshot snap) => [
    for (final line in parseQuickLines(_text.text, snap, mode: _type))
      if (!_removed.contains(line.key)) _edits[line.key] ?? line,
  ];

  /// Menambah kata di akhir baris tempat kursor berada.
  void _insert(String word) {
    final text = _text.text;
    final at = _text.selection.isValid
        ? _text.selection.baseOffset
        : text.length;
    var end = text.indexOf('\n', at);
    if (end < 0) end = text.length;
    final before = text.substring(0, end);
    final sep = before.isEmpty || before.endsWith(' ') || before.endsWith('\n')
        ? ''
        : ' ';
    final insert = '$sep${word.toLowerCase()}';
    _text.value = TextEditingValue(
      text: before + insert + text.substring(end),
      selection: TextSelection.collapsed(offset: end + insert.length),
    );
    _focus.requestFocus();
  }

  Future<void> _pickWallet(MoneySnapshot snap) async {
    final name = await _pickFrom([for (final w in snap.wallets) w.name]);
    if (name != null) _insert(name);
  }

  Future<void> _pickCategory(MoneySnapshot snap) async {
    final l = context.l10n;
    final kind = _type == 'income' ? 'income' : 'expense';
    final name = await _pickFrom([
      for (final c in snap.categories)
        if (c.kind == kind) categoryLabel(l, c),
    ]);
    if (name != null) _insert(name);
  }

  Future<String?> _pickFrom(List<String> names) => showAppSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SheetScroll(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            for (final n in names)
              ListTile(title: Text(n), onTap: () => Navigator.pop(ctx, n)),
          ],
        ),
      ),
    ),
  );

  Future<void> _voice() async {
    final rec = await VoiceRecordSheet.show(
      context,
      initialMode: VoiceRecordMode.textOnly,
    );
    final said = rec?.transcript.trim() ?? '';
    if (!mounted || said.isEmpty) return;
    final text = _text.text.trimRight();
    _text.text = text.isEmpty ? said : '$text\n$said';
    _text.selection = TextSelection.collapsed(offset: _text.text.length);
  }

  Future<void> _edit(QuickLine line, MoneySnapshot snap) async {
    if (line.isTransfer) {
      final to = await _pickFrom([
        for (final w in snap.wallets)
          if (w.id != line.walletId) w.name,
      ]);
      if (to == null || !mounted) return;
      final id = snap.wallets.firstWhere((w) => w.name == to).id;
      setState(() => _edits[line.key] = line.copyWith(toWalletId: id));
      return;
    }
    final result = await TxDraftSheet.show(
      context,
      draft: TxDraft(
        key: line.key,
        note: line.note,
        amount: line.amount,
        type: line.type,
        categoryId: line.categoryId,
        walletId: line.walletId,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (result.remove) {
        _removed.add(line.key);
        return;
      }
      final d = result.draft;
      _edits[line.key] = line.copyWith(
        note: d.note,
        amount: d.amount,
        type: d.type,
        walletId: d.walletId,
        categoryId: d.categoryId,
        categorySure: true,
      );
    });
  }

  Future<void> _save(List<QuickLine> lines) async {
    final l = context.l10n;
    final ready = lines.where((x) => x.isComplete).toList();
    if (ready.isEmpty || _saving) return;
    setState(() => _saving = true);
    final repo = ref.read(moneyRepositoryProvider);
    final now = DateTime.now();
    final at = _yesterday ? now.subtract(const Duration(days: 1)) : now;
    final ids = <String>[];
    for (final x in ready) {
      ids.add(
        await repo.saveTransaction(
          type: x.type,
          amount: x.amount,
          walletId: x.walletId,
          toWalletId: x.isTransfer ? x.toWalletId : null,
          categoryId: x.isTransfer ? null : x.categoryId,
          note: x.note,
          occurredAt: at,
        ),
      );
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l.quickSaved(ids.length)),
        action: SnackBarAction(
          label: l.receiptUndo,
          onPressed: () async {
            for (final id in ids) {
              await repo.deleteTransaction(id);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final snap = ref.watch(moneySnapshotProvider).value;
    final lines = snap == null ? const <QuickLine>[] : _lines(snap);
    final ready = lines.where((x) => x.isComplete).length;
    var out = 0, inc = 0;
    for (final x in lines) {
      if (x.type == 'expense') out += x.amount;
      if (x.type == 'income') inc += x.amount;
    }
    final totals = [
      if (out > 0) '−Rp${shortAmount(out)}',
      if (inc > 0) '+Rp${shortAmount(inc)}',
    ].join(' · ');

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SheetScroll(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xl,
              0,
              AppSpace.xl,
              AppSpace.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SheetHandle(),
                const SizedBox(height: AppSpace.sm),
                Row(
                  children: [
                    Expanded(
                      child: PillSegments<String>(
                        values: const ['expense', 'income', 'transfer'],
                        labels: [l.segOut, l.segIn, l.segMove],
                        colors: [c.expense, c.income, null],
                        selected: _type,
                        onChanged: (v) => setState(() {
                          _type = v;
                          _edits.clear();
                        }),
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    RoundButton(
                      icon: Icons.mic_none_rounded,
                      tone: RoundTone.soft,
                      tooltip: l.recordVoice,
                      onPressed: _voice,
                    ),
                    const SizedBox(width: AppSpace.sm),
                    RoundButton(
                      icon: Icons.document_scanner_outlined,
                      tone: RoundTone.soft,
                      tooltip: l.receiptScan,
                      onPressed: () =>
                          Navigator.pop(context, (_Exit.scan, _type)),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.md),
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.lg,
                    AppSpace.md,
                    AppSpace.md,
                    AppSpace.md,
                  ),
                  decoration: BoxDecoration(
                    color: c.subtle,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: c.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        key: const Key('quickText'),
                        controller: _text,
                        focusNode: _focus,
                        minLines: 3,
                        maxLines: 8,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.none,
                        style: journalStyle(context, size: 15),
                        decoration: InputDecoration.collapsed(
                          hintText: l.quickHint,
                          hintStyle: journalStyle(
                            context,
                            size: 15,
                            color: c.faint,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.sm,
                        children: [
                          Pill(
                            l.wallet,
                            icon: Icons.account_balance_wallet_outlined,
                            onTap: snap == null ? null : () => _pickWallet(snap),
                          ),
                          if (_type != 'transfer')
                            Pill(
                              l.category,
                              icon: Icons.sell_outlined,
                              onTap: snap == null
                                  ? null
                                  : () => _pickCategory(snap),
                            ),
                          Pill(
                            l.today,
                            background: _yesterday ? null : c.primarySoft,
                            foreground: _yesterday ? null : c.onPrimarySoft,
                            onTap: () => setState(() => _yesterday = false),
                          ),
                          Pill(
                            l.yesterday,
                            background: _yesterday ? c.primarySoft : null,
                            foreground: _yesterday ? c.onPrimarySoft : null,
                            onTap: () => setState(() => _yesterday = true),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (lines.isNotEmpty && snap != null) ...[
                  const SizedBox(height: AppSpace.lg),
                  CapsLabel(
                    l.quickReadCount(lines.length),
                    padding: const EdgeInsets.only(bottom: AppSpace.sm),
                    trailing: Text(
                      totals,
                      style: t.bodySmall?.copyWith(
                        color: c.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  RowsCard(
                    children: [
                      for (final x in lines)
                        _QuickRow(
                          line: x,
                          snap: snap,
                          onTap: () => _edit(x, snap),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpace.lg),
                FilledButton(
                  key: const Key('quickSave'),
                  onPressed: ready == 0 || _saving
                      ? null
                      : () => _save(lines),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(
                    ready == 0 ? l.save : l.quickSave(ready),
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                Text(
                  l.quickTip,
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(color: c.muted),
                ),
                const SizedBox(height: AppSpace.xs),
                Center(
                  child: TextButton.icon(
                    onPressed: () =>
                        Navigator.pop(context, (_Exit.fullForm, _type)),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.chevron_right_rounded, size: 18),
                    label: Text(l.quickFullForm),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickRow extends StatelessWidget {
  const _QuickRow({required this.line, required this.snap, this.onTap});

  final QuickLine line;
  final MoneySnapshot snap;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final category = snap.categoryById[line.categoryId];
    final wallet = snap.walletById[line.walletId]?.name ?? '';
    final to = snap.walletById[line.toWalletId]?.name;
    final title = line.note.isNotEmpty
        ? line.note
        : (category == null ? l.transfer : categoryLabel(l, category));
    final (sign, color) = switch (line.type) {
      'income' => ('+', c.income),
      'expense' => ('−', c.expense),
      _ => ('', c.ink),
    };
    final warn = line.isTransfer
        ? (line.isComplete ? null : l.quickNeedTarget)
        : (line.categorySure ? null : l.quickPickCategory);
    final meta = line.isTransfer
        ? '$wallet → ${to ?? '…'}'
        : warn == null
        ? '$wallet · ${category == null ? '' : categoryPath(l, snap, category)}'
        : '$wallet ·';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        child: Row(
          children: [
            line.isTransfer
                ? const TransferBadge(size: 36)
                : CategoryBadge(category: category, size: 36),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: AppSpace.xxs),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySmall?.copyWith(color: c.muted),
                        ),
                      ),
                      if (warn != null) ...[
                        const SizedBox(width: AppSpace.xs),
                        Flexible(
                          child: Pill(
                            warn,
                            dense: true,
                            background: c.warnSoft,
                            foreground: c.onWarnSoft,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Text(
              '$sign${rupiah(line.amount)}',
              style: t.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
