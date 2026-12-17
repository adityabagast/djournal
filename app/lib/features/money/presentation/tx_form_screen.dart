import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/database/app_database.dart';
import '../domain/money_snapshot.dart';
import '../../../providers.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import 'money_widgets.dart';
import '../../../core/widgets/image_viewer.dart';
import '../../../core/widgets/mascot.dart';
import '../domain/amount_expression.dart';
import '../domain/receipt_draft.dart';
import '../domain/receipt_parser.dart';
import 'amount_keypad.dart';
import 'categories_screen.dart';
import 'receipt_form_widgets.dart';
import 'receipt_reading_screen.dart';
import 'receipt_sheets.dart';
import 'wallet_form_sheet.dart';
import '../../../core/tokens.dart';

/// Form catat / edit transaksi (pengeluaran, pemasukan, atau transfer antar
/// dompet). [existing] null = transaksi baru.
class TxFormScreen extends ConsumerStatefulWidget {
  const TxFormScreen({
    super.key,
    this.existing,
    this.initialDate,
    this.initialWalletId,
    this.initialType,
    this.sharedReceipt,
    this.fromScan = false,
    this.startScan = false,
    this.repeatOf,
  });

  /// "Catat lagi": transaksi baru dengan isi sama, waktu sekarang.
  final MoneyTx? repeatOf;

  /// Langsung minta foto struk saat form terbuka (ikon scan di Beranda).
  final bool startScan;

  final MoneyTx? existing;

  /// Gambar struk dari Bagikan › Nyawtat; langsung dibaca saat form terbuka.
  final String? sharedReceipt;

  /// [existing] baru saja dibuat dari scan struk.
  final bool fromScan;

  /// Dompet dan jenis awal untuk transaksi baru (mis. dari kartu dompet).
  final String? initialWalletId;
  final String? initialType;

  /// Tanggal awal untuk transaksi baru (mis. dari kalender Keuangan).
  final DateTime? initialDate;

  static Future<void> open(
    BuildContext context, {
    MoneyTx? existing,
    DateTime? initialDate,
    String? initialWalletId,
    String? initialType,
    String? sharedReceipt,
    bool startScan = false,
    MoneyTx? repeatOf,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TxFormScreen(
          existing: existing,
          initialDate: initialDate,
          initialWalletId: initialWalletId,
          initialType: initialType,
          sharedReceipt: sharedReceipt,
          startScan: startScan,
          repeatOf: repeatOf,
        ),
      ),
    );
  }

  @override
  ConsumerState<TxFormScreen> createState() => _TxFormScreenState();
}

class _TxFormScreenState extends ConsumerState<TxFormScreen> {
  /// Nominal dari keypad kalkulator (bisa berupa hitungan).
  AmountExpression _expr = const AmountExpression();

  /// Keypad terbuka; transaksi baru langsung membukanya.
  bool _keypad = false;
  final _note = TextEditingController();
  final _noteFocus = FocusNode();
  late String _type;
  String? _categoryId;

  /// Dompet transaksi; untuk transfer = dompet asal.
  String? _walletId;

  /// Dompet tujuan, hanya untuk transfer.
  String? _toWalletId;
  late DateTime _occurredAt;
  String? _receiptPath;

  /// Struk yang mengisi form ini, kalau ada.
  ReceiptScan? _scan;
  late bool _fromScan = widget.fromScan;

  /// Dompet dipilih sendiri oleh user, bukan bawaan form.
  late bool _walletPicked =
      widget.existing != null || widget.initialWalletId != null;

  /// Struk tidak jelas dibayar dari dompet mana: user harus memilih.
  bool _askWallet = false;
  String? _payApp;
  final _walletKey = GlobalKey();
  bool _showAmountError = false;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final r = widget.repeatOf;
    _type = e?.type ?? r?.type ?? widget.initialType ?? 'expense';
    _categoryId = e?.categoryId ?? r?.categoryId;
    _walletId = e?.walletId ?? r?.walletId ?? widget.initialWalletId;
    _toWalletId = e?.toWalletId ?? r?.toWalletId;
    if (r != null) {
      _expr = AmountExpression.of(r.amount);
      _note.text = r.note ?? '';
    }
    _occurredAt =
        e?.occurredAt.toLocal() ?? widget.initialDate ?? DateTime.now();
    _keypad = e == null && widget.sharedReceipt == null && !widget.startScan;
    if (widget.startScan) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scanReceipt();
      });
    }
    // Keyboard sistem dan keypad tidak tampil bersamaan.
    _noteFocus.addListener(() {
      if (_noteFocus.hasFocus && _keypad) _closeKeypad();
    });
    if (e != null) {
      _expr = AmountExpression.of(e.amount);
      _note.text = e.note ?? '';
      ref.read(attachmentRepositoryProvider).getAttachmentForTx(e.id).then((
        att,
      ) {
        if (mounted && att != null && att.localPath != null) {
          setState(() => _receiptPath = att.localPath);
        }
      });
    }
    if (widget.sharedReceipt case final path?) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _readReceipt(path));
    }
  }

  @override
  void dispose() {
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
    );
    if (!mounted) return;
    final t = time ?? TimeOfDay.fromDateTime(_occurredAt);
    setState(() {
      _occurredAt = DateTime(date.year, date.month, date.day, t.hour, t.minute);
    });
  }

  Future<void> _pickReceipt() async {
    final source = await showImageSourcePicker(context);
    if (source == null || !mounted) return;
    final path = await ref
        .read(attachmentRepositoryProvider)
        .pickAndStoreImage(source: source);
    if (path != null && mounted) {
      setState(() => _receiptPath = path);
    }
  }

  void _removeReceipt() {
    setState(() => _receiptPath = null);
  }

  Future<void> _scanReceipt() async {
    FocusScope.of(context).unfocus();
    final source = await ReceiptSourceSheet.show(
      context,
      canDetach: _fromScan && _receiptPath != null,
    );
    if (!mounted) return;
    switch (source) {
      case ReceiptSource.camera:
        await _captureReceipt();
      case ReceiptSource.gallery:
        final path = await ref.read(receiptScanServiceProvider).pick();
        if (path != null && mounted) await _readReceipt(path);
      case ReceiptSource.detach:
        _removeReceipt();
      case null:
    }
  }

  Future<void> _captureReceipt() async {
    final path = await ref.read(receiptScanServiceProvider).capture();
    if (path != null && mounted) await _readReceipt(path);
  }

  /// Baca struk di [path]. Total yang jelas langsung dicatat; selain itu form
  /// diisi dan user yang menyimpan.
  Future<void> _readReceipt(String path) async {
    final service = ref.read(receiptScanServiceProvider);
    final scan = await ReceiptReadingScreen.open(context, path);
    if (!mounted) return;
    if (scan == null) {
      await service.discard(path);
      _leaveIfShared();
      return;
    }
    if (scan.total == null) {
      final retake = await ReceiptUnreadableSheet.show(context);
      if (!mounted) return;
      if (retake == false) {
        final stored = await service.store(path);
        if (!mounted) return;
        setState(() {
          _receiptPath = stored;
          _keypad = true;
        });
        return;
      }
      await service.discard(path);
      if (retake == true && mounted) {
        await _captureReceipt();
      } else {
        _leaveIfShared();
      }
      return;
    }

    final snap = await _loadedSnapshot();
    if (!mounted) return;
    final draft = receiptDraft(
      scan,
      snap,
      now: widget.initialDate ?? DateTime.now(),
      walletId: _walletPicked ? _walletId : null,
    );
    final same = receiptDuplicate(scan, draft, snap);
    if (same != null && same.id != widget.existing?.id) {
      final keep = await ReceiptDuplicateSheet.show(context, (
        amount: same.amount,
        note: same.note ?? '',
        category: null,
        wallet: snap.walletById[same.walletId]?.name ?? '',
        occurredAt: same.occurredAt,
      ));
      if (!mounted) return;
      if (keep != true) {
        await service.discard(path);
        _leaveIfShared();
        return;
      }
    }

    // Isian user di form tidak boleh hilang karena disimpan otomatis.
    final untouched =
        !_isEdit &&
        _scan == null &&
        _type == 'expense' &&
        _expr.amount == 0 &&
        _note.text.trim().isEmpty;
    final stored = await service.store(path);
    if (!mounted) return;
    if (scan.sure && untouched && draft.walletId != null) {
      await _saveScanned(draft, snap, stored);
    } else {
      _fillFromScan(scan, draft, stored);
    }
  }

  void _fillFromScan(ReceiptScan scan, ReceiptDraft draft, String stored) {
    setState(() {
      _type = 'expense';
      _expr = AmountExpression.of(draft.amount);
      // Catatan yang diketik user dipertahankan; hasil scan lama diganti.
      if (_note.text.trim().isEmpty || _fromScan) _note.text = draft.note;
      _categoryId = draft.categoryId;
      _walletId = draft.walletId;
      _walletPicked = false;
      _askWallet = draft.walletId == null;
      _payApp = draft.payApp;
      if (scan.when != null) _occurredAt = draft.occurredAt;
      _receiptPath = stored;
      _scan = scan;
      _fromScan = true;
      _keypad = false;
      _showAmountError = false;
    });
  }

  Future<void> _saveScanned(
    ReceiptDraft draft,
    MoneySnapshot snap,
    String stored,
  ) async {
    final l = context.l10n;
    final category = snap.categoryById[draft.categoryId];
    final overBudget =
        category != null &&
        _exceedsBudget(category.id, draft.amount, at: draft.occurredAt);
    final repo = ref.read(moneyRepositoryProvider);
    setState(() => _saving = true);
    final txId = await repo.saveTransaction(
      type: 'expense',
      amount: draft.amount,
      walletId: draft.walletId!,
      categoryId: draft.categoryId,
      note: draft.note,
      occurredAt: draft.occurredAt,
    );
    await ref.read(attachmentRepositoryProvider).syncTxAttachment(txId, stored);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _keypad = false;
    });

    final action = await ReceiptSavedSheet.show(
      context,
      (
        amount: draft.amount,
        note: draft.note,
        category: category == null ? null : categoryPath(l, snap, category),
        wallet: snap.walletById[draft.walletId]?.name ?? '',
        occurredAt: draft.occurredAt,
      ),
      warning: overBudget
          ? l.toastBudgetOver(
              categoryLabel(l, snap.categoryById[snap.rootIdOf(category.id)]!),
            )
          : null,
    );
    if (!mounted) return;
    switch (action) {
      case ReceiptSavedAction.edit:
        final saved = ref
            .read(moneySnapshotProvider)
            .value
            ?.transactions
            .where((t) => t.id == txId)
            .firstOrNull;
        if (saved == null) return Navigator.of(context).pop();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => TxFormScreen(existing: saved, fromScan: true),
          ),
        );
      case ReceiptSavedAction.undo:
        await repo.deleteTransaction(txId);
        if (!mounted) return;
        showMascotSnackBar(context, MascotPose.halo, l.receiptUndone);
        _leaveIfShared();
      case ReceiptSavedAction.another:
        await _scanReceipt();
      case null:
        Navigator.of(context).pop();
    }
  }

  /// Form yang dibuka lewat Bagikan tidak ditinggal kosong.
  void _leaveIfShared() {
    if (widget.sharedReceipt != null && mounted) Navigator.of(context).pop();
  }

  /// Data keuangan; ditunggu kalau app baru dibuka lewat Bagikan.
  Future<MoneySnapshot> _loadedSnapshot() async {
    final now = ref.read(moneySnapshotProvider).value;
    if (now != null) return now;
    final ready = Completer<MoneySnapshot>();
    final sub = ref.listenManual(moneySnapshotProvider, (_, next) {
      final value = next.value;
      if (value != null && !ready.isCompleted) ready.complete(value);
    });
    try {
      return await ready.future;
    } finally {
      sub.close();
    }
  }

  void _openKeypad() {
    FocusScope.of(context).unfocus();
    setState(() => _keypad = true);
  }

  /// Tutup keypad; hitungan diringkas jadi hasilnya kalau sah.
  void _closeKeypad() {
    if (_expr.isNegative || _expr.isTooLarge) return;
    setState(() {
      _expr = _expr.collapse();
      _keypad = false;
    });
  }

  void _pressKey(String key) => setState(() {
    _expr = _expr.press(key);
    _showAmountError = false;
  });

  Future<void> _save(MoneySnapshot snap, List<Wallet> wallets) async {
    final amount = _expr.amount;
    if (amount <= 0) {
      setState(() {
        _showAmountError = true;
        _keypad = true;
      });
      return;
    }
    if (_askWallet && _walletId == null) {
      showMascotSnackBar(
        context,
        MascotPose.halo,
        context.l10n.receiptPickWallet,
      );
      if (_walletKey.currentContext case final hint?) {
        await Scrollable.ensureVisible(
          hint,
          alignment: 0.5,
          duration: AppMotion.short,
        );
      }
      return;
    }
    setState(() => _saving = true);
    final isTransfer = _type == 'transfer';
    final categoryId = isTransfer ? null : _categoryId;
    final overBudget = categoryId != null && _exceedsBudget(categoryId, amount);
    final txId = await ref
        .read(moneyRepositoryProvider)
        .saveTransaction(
          id: widget.existing?.id,
          type: _type,
          amount: amount,
          walletId: _walletId ?? wallets.first.id,
          toWalletId: isTransfer ? _toWalletId : null,
          categoryId: categoryId,
          note: _note.text,
          occurredAt: _occurredAt,
        );
    await ref
        .read(attachmentRepositoryProvider)
        .syncTxAttachment(txId, _receiptPath);

    if (!mounted) return;
    final l = context.l10n;
    if (overBudget) {
      final cat = snap.categoryById[snap.rootIdOf(categoryId)]!;
      showMascotSnackBar(
        context,
        MascotPose.sedih,
        l.toastBudgetOver(categoryLabel(l, cat)),
      );
    } else {
      showMascotSnackBar(
        context,
        MascotPose.senang,
        isTransfer ? l.toastTransferSaved : l.toastTxSaved,
      );
    }
    Navigator.of(context).pop();
  }

  /// Apakah pengeluaran ini membuat kategorinya lewat budget bulan itu.
  /// Budget dipasang di kategori utama, jadi subkategori ikut induknya.
  bool _exceedsBudget(String categoryId, int amount, {DateTime? at}) {
    final snap = ref.read(moneySnapshotProvider).value;
    if (_type != 'expense' || snap == null) return false;
    final month = snap.periodKeyOf(at ?? _occurredAt);
    final rootId = snap.rootIdOf(categoryId);
    final budget = snap.budgetFor(rootId, month);
    if (budget <= 0) return false;
    // Saat edit, nominal lama sudah termasuk di spentIn: jangan dihitung dua kali.
    final old = widget.existing;
    final oldAmount =
        old != null &&
            old.type == 'expense' &&
            old.categoryId != null &&
            snap.rootIdOf(old.categoryId!) == rootId &&
            snap.periodKeyOf(parseLocalDate(old.localDate)) == month
        ? old.amount
        : 0;
    return snap.spentIn(rootId, month) - oldAmount + amount > budget;
  }

  /// Saldo [walletId] tanpa pengaruh transaksi yang sedang diedit, supaya
  /// peringatan saldo kurang tidak menghitung nominal lamanya dua kali.
  int _balanceExcludingThis(MoneySnapshot snap, String walletId) {
    var balance = snap.balanceOf(walletId);
    final e = widget.existing;
    if (e == null) return balance;
    if (e.walletId == walletId) {
      balance += e.type == 'income' ? -e.amount : e.amount;
    }
    if (e.type == 'transfer' && e.toWalletId == walletId) balance -= e.amount;
    return balance;
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteTxConfirm),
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
    await ref
        .read(moneyRepositoryProvider)
        .deleteTransaction(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final snap = ref.watch(moneySnapshotProvider).value;

    if (snap == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;
    // Kategori utama aktif, plus kategori tersembunyi yang dipakai transaksi
    // yang sedang diedit supaya tetap terpilih.
    final current = snap.categoryById[widget.existing?.categoryId];
    final currentRoot = current == null
        ? null
        : snap.categoryById[snap.rootIdOf(current.id)];
    final roots = [
      ...snap.categories.where((c) => c.kind == _type),
      if (currentRoot != null &&
          currentRoot.isArchived &&
          currentRoot.kind == _type)
        currentRoot,
    ];
    List<Category> subsOf(Category root) => [
      ...snap.childrenOf(root.id),
      if (current != null && current.isArchived && current.parentId == root.id)
        current,
    ];
    // Kategori terpilih harus sesuai jenis (pengeluaran/pemasukan).
    final selectable = {
      for (final r in roots) ...[r.id, for (final s in subsOf(r)) s.id],
    };
    if (_categoryId == null || !selectable.contains(_categoryId)) {
      _categoryId = roots.isEmpty ? null : roots.first.id;
    }
    final selectedRoot = _categoryId == null
        ? null
        : snap.categoryById[snap.rootIdOf(_categoryId!)];
    final subs = selectedRoot == null
        ? const <Category>[]
        : subsOf(selectedRoot);
    // Dompet aktif, plus dompet arsip yang dipakai transaksi yang sedang
    // diedit supaya pilihannya tetap terlihat.
    final e = widget.existing;
    final wallets = [
      ...snap.wallets,
      for (final id in {e?.walletId, e?.toWalletId})
        if (snap.walletById[id]?.isArchived ?? false) snap.walletById[id]!,
    ];
    final isTransfer = _type == 'transfer';
    if (isTransfer || wallets.isEmpty) _askWallet = false;
    if (!_askWallet) _walletId ??= wallets.firstOrNull?.id;
    // Tujuan transfer harus dompet lain yang masih ada.
    if (isTransfer &&
        (_toWalletId == _walletId ||
            !wallets.any((w) => w.id == _toWalletId))) {
      _toWalletId = wallets.where((w) => w.id != _walletId).firstOrNull?.id;
    }
    final canSave = !isTransfer || _toWalletId != null;
    final receiptPath = _receiptPath;
    final Widget? receiptTop;
    if (_scan case final scan? when !scan.sure) {
      receiptTop = ReceiptTotalCheck(
        choices: scan.choices,
        amount: _expr.amount,
        isNew: !_isEdit,
        onPick: (amount) => setState(() => _expr = AmountExpression.of(amount)),
        onRetake: _captureReceipt,
      );
    } else if (_fromScan && receiptPath != null) {
      receiptTop = ReceiptAttachedRow(
        path: receiptPath,
        onReplace: _scanReceipt,
      );
    } else {
      receiptTop = null;
    }

    final now = DateTime.now();
    final sameDay = toLocalDate(_occurredAt) == toLocalDate(now);
    final whenLabel = sameDay
        ? '${l.today} · ${hhmm(_occurredAt)}'
        : '${DateFormat('EEE, d MMM y', context.localeTag).format(_occurredAt)} · ${hhmm(_occurredAt)}';

    final canScan =
        !_isEdit &&
        !isTransfer &&
        ref.watch(receiptScanServiceProvider).canScan;
    final c = context.colors;

    Widget label(String text) => Text(
      text,
      style: t.bodySmall?.copyWith(
        fontSize: AppFontSize.body,
        fontWeight: FontWeight.w600,
        color: c.muted,
      ),
    );

    // Kolom catatan dengan label di dalam (R.11/R.12).
    final noteField = TextField(
      controller: _note,
      focusNode: _noteFocus,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: isTransfer ? l.transferNoteHint : l.noteHint,
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: AppSpace.lg, right: AppSpace.md),
          child: Text(
            l.note,
            style: TextStyle(fontSize: AppFontSize.body, color: c.muted),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );

    final categoryHeader = Row(
      children: [
        label(l.category),
        if (_categoryId != null)
          Expanded(
            child: Text(
              ' · ${categoryPath(l, snap, snap.categoryById[_categoryId]!)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.bodySmall?.copyWith(
                fontSize: AppFontSize.body,
                fontWeight: FontWeight.w500,
              ),
            ),
          )
        else
          const Spacer(),
        TextButton(
          onPressed: () => CategoriesScreen.open(context, kind: _type),
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            foregroundColor: c.onPrimarySoft,
          ),
          child: Text(l.manage),
        ),
      ],
    );
    List<Widget> categoryPills() => [
      for (final cat in roots)
        TxCategoryPill(
          category: cat,
          selected: cat.id == selectedRoot?.id,
          onTap: () => setState(() => _categoryId = cat.id),
        ),
    ];

    final timeCard = Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: c.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: _pickDateTime,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.lg,
          ),
          child: Row(
            children: [
              label(l.time),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  whenLabel,
                  textAlign: TextAlign.end,
                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              Icon(Icons.chevron_right, size: 20, color: c.muted),
            ],
          ),
        ),
      ),
    );

    final walletHint = _askWallet
        ? Padding(
            key: _walletKey,
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: ReceiptWalletHint(app: _payApp),
          )
        : null;
    void pickWallet(String id) => setState(() {
      _walletId = id;
      _walletPicked = true;
      _askWallet = false;
    });

    // Keypad terbuka (R.11): catatan, kategori bergulir, dompet & waktu ringkas.
    final compact = _keypad && !isTransfer;

    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        titleSpacing: 0,
        title: Text(_isEdit ? l.editTxTitle : l.addTxTitle),
        actions: [
          if (canScan)
            RoundButton(
              icon: Icons.document_scanner_outlined,
              tone: RoundTone.soft,
              tooltip: l.scanReceiptTooltip,
              onPressed: _scanReceipt,
            ),
          if (_isEdit)
            IconButton(
              tooltip: l.delete,
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
            ),
          const SizedBox(width: AppSpace.md),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.sm,
          AppSpace.xl,
          AppSpace.xl,
        ),
        children: [
          PillSegments<String>(
            values: const ['expense', 'income', 'transfer'],
            labels: [l.expense, l.income, l.transfer],
            selected: _type,
            onChanged: (type) {
              HapticFeedback.selectionClick();
              setState(() => _type = type);
            },
          ),
          const SizedBox(height: AppSpace.lg),
          AmountDisplay(
            expression: _expr,
            active: _keypad,
            showError: _showAmountError,
            color: switch (_type) {
              'expense' => c.expense,
              'income' => c.income,
              _ => null,
            },
            onTap: _openKeypad,
          ),
          const SizedBox(height: AppSpace.lg),
          if (receiptTop != null) ...[
            receiptTop,
            const SizedBox(height: AppSpace.lg),
          ],
          if (compact) ...[
            noteField,
            const SizedBox(height: AppSpace.md),
            categoryHeader,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(spacing: AppSpace.sm, children: categoryPills()),
            ),
            const SizedBox(height: AppSpace.md),
            ?walletHint,
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                _MenuChip<String>(
                  icon: Icons.account_balance_wallet_outlined,
                  label: snap.walletById[_walletId]?.name ?? l.wallet,
                  items: [for (final w in wallets) (w.id, w.name)],
                  onSelected: pickWallet,
                ),
                _MenuChip<void>(
                  icon: Icons.calendar_today_outlined,
                  label: whenLabel,
                  onTap: _pickDateTime,
                ),
              ],
            ),
          ] else ...[
            if (isTransfer)
              _TransferWallets(
                wallets: wallets,
                fromId: _walletId,
                toId: _toWalletId,
                balanceOf: (id) => _balanceExcludingThis(snap, id),
                amount: _expr.amount,
                label: label,
                hideAmounts: hideAmounts,
                onFrom: (id) => setState(() {
                  if (id == _toWalletId) _toWalletId = _walletId;
                  _walletId = id;
                }),
                onTo: (id) => setState(() => _toWalletId = id),
                onSwap: () => setState(() {
                  final from = _walletId;
                  _walletId = _toWalletId;
                  _toWalletId = from;
                }),
              )
            else ...[
              categoryHeader,
              Wrap(
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: categoryPills(),
              ),
              if (selectedRoot != null && subs.isNotEmpty)
                TxSubcategoryRow(
                  root: selectedRoot,
                  subs: subs,
                  selectedId: _categoryId,
                  onSelect: (id) => setState(() => _categoryId = id),
                ),
              const SizedBox(height: AppSpace.lg),
              label(l.wallet),
              const SizedBox(height: AppSpace.sm),
              ?walletHint,
              TxWalletChips(
                wallets: wallets,
                selectedId: _walletId,
                onSelect: pickWallet,
              ),
            ],
            const SizedBox(height: AppSpace.lg),
            timeCard,
            const SizedBox(height: AppSpace.md),
            noteField,
            // Foto struk sudah tampil di atas kalau baru discan.
            if (receiptTop is! ReceiptAttachedRow) ...[
              const SizedBox(height: AppSpace.md),
              TxReceiptSection(
                receiptPath: _receiptPath,
                onPickReceipt: _pickReceipt,
                onRemoveReceipt: _removeReceipt,
              ),
            ],
          ],
        ],
      ),
      // Keypad dan tombol simpan bergantian dengan geser + fade; tinggi bilah
      // ikut beranimasi supaya isi form tidak melompat.
      bottomNavigationBar: _BottomBarSwitcher(
        child: _keypad
            ? AmountKeypad(
                key: const ValueKey('keypad'),
                expression: _expr,
                onKey: _pressKey,
                onDone: _closeKeypad,
                onSave: _saving || !canSave
                    ? null
                    : () {
                        _closeKeypad();
                        _save(snap, wallets);
                      },
              )
            : Container(
                key: const ValueKey('save'),
                padding: EdgeInsets.fromLTRB(
                  AppSpace.xl,
                  AppSpace.md,
                  AppSpace.xl,
                  AppSpace.md + MediaQuery.paddingOf(context).bottom,
                ),
                color: c.background,
                child: FilledButton(
                  onPressed: _saving || !canSave
                      ? null
                      : () => _save(snap, wallets),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    isTransfer ? l.saveTransfer : l.saveTx,
                    style: const TextStyle(
                      fontSize: AppFontSize.title,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Chip ringkas dengan ikon + panah bawah (Dompet, Waktu) di R.11.
/// [items] = pilihan menu; tanpa [items], [onTap] dipanggil.
class _MenuChip<T> extends StatelessWidget {
  const _MenuChip({
    required this.icon,
    required this.label,
    this.items = const [],
    this.onSelected,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final List<(T, String)> items;
  final ValueChanged<T>? onSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: c.onPrimarySoft),
            const SizedBox(width: AppSpace.sm),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppFontSize.body,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: AppSpace.xs),
            Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: c.muted),
          ],
        ),
      ),
    );
    final shape = StadiumBorder(side: BorderSide(color: c.line));
    if (items.isEmpty) {
      return Material(
        color: c.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: body),
      );
    }
    return Material(
      color: c.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<T>(
        tooltip: label,
        onSelected: onSelected,
        itemBuilder: (_) => [
          for (final (value, text) in items)
            PopupMenuItem(value: value, child: Text(text)),
        ],
        child: body,
      ),
    );
  }
}

/// Bilah bawah yang berganti isi (keypad ⇄ tombol simpan) dengan halus.
class _BottomBarSwitcher extends StatelessWidget {
  const _BottomBarSwitcher({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedSize(
      duration: still ? Duration.zero : AppMotion.medium,
      curve: AppMotion.curve,
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(
        duration: still ? Duration.zero : AppMotion.medium,
        reverseDuration: still ? Duration.zero : AppMotion.short,
        switchInCurve: AppMotion.enter,
        switchOutCurve: AppMotion.exit,
        // Isi lama tidak ikut menentukan tinggi; ia turun di belakang yang
        // baru sementara AnimatedSize menyesuaikan tinggi.
        layoutBuilder: (current, previous) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            for (final p in previous)
              Positioned(left: 0, right: 0, bottom: 0, child: p),
            ?current,
          ],
        ),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.25),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Pilihan kategori utama: chip kecil dengan titik warna kategori.
class TxCategoryPill extends StatelessWidget {
  const TxCategoryPill({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? context.colors.primarySoft : context.colors.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? Colors.transparent : context.colors.line,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: context.colors.fg(hexColor(category.color)),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Text(
                  categoryLabel(context.l10n, category),
                  style: TextStyle(
                    fontSize: AppFontSize.body,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? context.colors.onPrimarySoft
                        : context.colors.ink,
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

/// Baris subkategori di bawah kategori utama yang terpilih: teks kecil
/// dengan garis di kiri, pilihan aktif bergaris bawah. "Semua X" = tanpa
/// subkategori.
class TxSubcategoryRow extends StatelessWidget {
  const TxSubcategoryRow({
    super.key,
    required this.root,
    required this.subs,
    required this.selectedId,
    required this.onSelect,
  });

  final Category root;
  final List<Category> subs;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      margin: const EdgeInsets.only(top: AppSpace.md, left: AppSpace.xs),
      padding: const EdgeInsets.only(left: AppSpace.md),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: context.colors.line, width: 2)),
      ),
      child: Wrap(
        spacing: 14,
        children: [
          for (final (id, text) in [
            (root.id, l.allOfCategory(categoryLabel(l, root))),
            for (final s in subs) (s.id, categoryLabel(l, s)),
          ])
            Semantics(
              selected: id == selectedId,
              button: true,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelect(id);
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: 36),
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.only(bottom: AppSpace.xxs),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: id == selectedId
                              ? context.colors.primary
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: AppFontSize.body,
                        fontWeight: id == selectedId
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: id == selectedId
                            ? context.colors.ink
                            : context.colors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Pilihan dompet berbentuk chip. [disabledId] tidak bisa dipilih (dompet
/// asal di baris tujuan transfer).
class TxWalletChips extends StatelessWidget {
  const TxWalletChips({
    super.key,
    required this.wallets,
    required this.selectedId,
    required this.onSelect,
    this.disabledId,
  });

  final List<Wallet> wallets;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final String? disabledId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final w in wallets)
          Builder(
            builder: (context) {
              final on = w.id == selectedId;
              final off = w.id == disabledId;
              return Semantics(
                button: true,
                selected: on,
                enabled: !off,
                child: Material(
                  color: on ? c.primarySoft : (off ? c.track : c.surface),
                  shape: StadiumBorder(
                    side: BorderSide(color: on ? Colors.transparent : c.line),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: off
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            onSelect(w.id);
                          },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.lg,
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            w.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSize.body,
                              fontWeight: on
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: off
                                  ? c.muted
                                  : on
                                  ? c.onPrimarySoft
                                  : c.ink,
                              decoration: off
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Kartu "Dari → Ke" untuk transfer: pilih dompet asal dan tujuan, tukar
/// keduanya, dan peringatan kalau saldo asal kurang. Tetap boleh disimpan,
/// karena saldo di app belum tentu sama persis dengan saldo sungguhan.
class _TransferWallets extends StatelessWidget {
  const _TransferWallets({
    required this.wallets,
    required this.fromId,
    required this.toId,
    required this.balanceOf,
    required this.amount,
    required this.label,
    required this.onFrom,
    required this.onTo,
    required this.onSwap,
    required this.hideAmounts,
  });

  final List<Wallet> wallets;
  final String? fromId;
  final String? toId;
  final int Function(String walletId) balanceOf;
  final int amount;
  final Widget Function(String text) label;
  final ValueChanged<String> onFrom;
  final ValueChanged<String> onTo;
  final VoidCallback onSwap;
  final bool hideAmounts;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final small = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.colors.muted);
    final from = wallets.where((w) => w.id == fromId).firstOrNull;
    final hasTo = toId != null;

    Widget header(String title, String? walletId) => Row(
      children: [
        label(title),
        const Spacer(),
        if (walletId != null)
          Text(
            l.walletBalance(
              '${balanceOf(walletId) < 0 ? '−' : ''}'
              '${rupiah(balanceOf(walletId), hide: hideAmounts)}',
            ),
            style: small,
          ),
      ],
    );

    final to = wallets.where((w) => w.id == toId).firstOrNull;
    String bal(int v) => '${v < 0 ? '−' : ''}${rupiah(v, hide: hideAmounts)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header(l.transferFrom, fromId),
        const SizedBox(height: AppSpace.sm),
        TxWalletChips(wallets: wallets, selectedId: fromId, onSelect: onFrom),
        if (from != null && hasTo && amount > balanceOf(from.id))
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.sm),
            child: Text(
              l.transferOverdraw(from.name),
              style: small?.copyWith(color: context.colors.warning),
            ),
          ),
        SizedBox(
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Divider(height: 1, color: context.colors.line),
              RoundButton(
                icon: Icons.swap_vert_rounded,
                tone: RoundTone.soft,
                tooltip: l.swapWallets,
                onPressed: hasTo ? onSwap : null,
              ),
            ],
          ),
        ),
        header(l.transferTo, toId),
        const SizedBox(height: AppSpace.sm),
        if (wallets.length >= 2)
          TxWalletChips(
            wallets: wallets,
            selectedId: toId,
            onSelect: onTo,
            disabledId: fromId,
          )
        else
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.md,
              AppSpace.sm,
              AppSpace.sm,
              AppSpace.sm,
            ),
            decoration: BoxDecoration(
              color: context.colors.warnSoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.transferNeedsTwoWallets,
                    style: small?.copyWith(color: context.colors.onWarnSoft),
                  ),
                ),
                TextButton(
                  onPressed: () => WalletFormSheet.open(context),
                  child: Text(l.addWallet),
                ),
              ],
            ),
          ),
        // Kartu info "Setelah transfer" (R.13).
        if (from != null && to != null && amount > 0) ...[
          const SizedBox(height: AppSpace.md),
          Container(
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(
              color: context.colors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Text(
              l.afterTransfer(
                from.name,
                bal(balanceOf(from.id) - amount),
                to.name,
                bal(balanceOf(to.id) + amount),
              ),
              style: TextStyle(
                fontSize: AppFontSize.body,
                height: 1.45,
                color: context.colors.onPrimarySoft,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
