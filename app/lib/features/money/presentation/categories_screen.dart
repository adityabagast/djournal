import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/database/app_database.dart';
import '../domain/money_snapshot.dart';
import '../../../providers.dart';
import 'category_icons.dart';
import '../../../core/widgets/common.dart';
import 'money_widgets.dart';
import '../../../core/widgets/mascot.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/controls.dart';

/// Pilihan warna kategori: 10 warna yang mudah dibedakan, termasuk warna
/// beberapa kategori bawaan.
const categoryPalette = [
  '#9A3412', // karat
  '#B45309', // jingga
  '#7A5A00', // mustard
  '#4D7C0F', // zaitun
  '#1F5F4E', // hijau Nyawtat
  '#0E7490', // biru laut
  '#1E4E79', // biru tua
  '#6B2C7A', // ungu
  '#8A2D5C', // magenta
  '#4A4E4C', // abu-abu
];

/// Jumlah transaksi kategori ini, termasuk subkategorinya.
int _txCount(MoneySnapshot snap, String categoryId) => snap.transactions
    .where(
      (t) =>
          t.categoryId != null &&
          (t.categoryId == categoryId ||
              snap.categoryById[t.categoryId]?.parentId == categoryId),
    )
    .length;

/// Halaman "Kelola kategori": urutkan (tahan & geser), sembunyikan,
/// gabungkan, hapus, dan tambah kategori. Dibuka dari Pengaturan › Data dan
/// dari form catat transaksi.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key, this.kind = 'expense'});

  /// Tab yang dibuka pertama: 'expense' atau 'income'.
  final String kind;

  static Future<void> open(BuildContext context, {String kind = 'expense'}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => CategoriesScreen(kind: kind)),
      );

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  late String _kind = widget.kind;
  bool _hiddenOpen = false;

  /// Urutan yang baru digeser, dipakai sampai database selesai menyimpan
  /// supaya daftar tidak "melompat balik" sesaat.
  List<String>? _pendingOrder;

  Future<void> _onReorder(
    List<Category> active,
    List<Category> hidden,
    int oldIndex,
    int newIndex,
  ) async {
    final ids = active.map((c) => c.id).toList();
    ids.insert(newIndex, ids.removeAt(oldIndex));
    setState(() => _pendingOrder = ids);
    await ref.read(moneyRepositoryProvider).reorderCategories([
      ...ids,
      ...hidden.map((c) => c.id),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final snap = ref.watch(moneySnapshotProvider).value;

    var active = snap == null
        ? <Category>[]
        : snap.categories.where((c) => c.kind == _kind).toList();
    final hidden = snap == null
        ? <Category>[]
        : snap.hiddenCategories.where((c) => c.kind == _kind).toList();
    final pending = _pendingOrder;
    if (pending != null) {
      if (active.map((c) => c.id).join() == pending.join()) {
        _pendingOrder = null;
      } else if (pending.toSet().containsAll(active.map((c) => c.id))) {
        final byId = {for (final c in active) c.id: c};
        active = [for (final id in pending) ?byId[id]];
      }
    }

    return Scaffold(
      appBar: BackAppBar(title: l.manageCategories),
      body: snap == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                AppSpace.xs,
                AppSpace.xl,
                AppSpace.xxxl,
              ),
              children: [
                PillSegments<String>(
                  values: const ['expense', 'income'],
                  labels: [l.expense, l.income],
                  selected: _kind,
                  onChanged: (k) => setState(() {
                    _kind = k;
                    _pendingOrder = null;
                  }),
                ),
                const SizedBox(height: AppSpace.md),
                if (active.isNotEmpty)
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                    child: ReorderableListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      proxyDecorator: (child, _, _) => Material(
                        color: c.surface,
                        elevation: 4,
                        shadowColor: c.shadow,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: child,
                      ),
                      onReorderItem: (from, to) =>
                          _onReorder(active, hidden, from, to),
                      children: [
                        for (final (i, cat) in active.indexed)
                          _CategoryRow(
                            key: ValueKey(cat.id),
                            index: i,
                            category: cat,
                            snapshot: snap,
                          ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.xs,
                    AppSpace.sm,
                    AppSpace.xs,
                    0,
                  ),
                  child: Text(
                    l.categoryReorderHint,
                    style: TextStyle(
                      fontSize: AppFontSize.meta,
                      color: c.muted,
                    ),
                  ),
                ),
                if (hidden.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.md),
                  _HiddenBox(
                    open: _hiddenOpen,
                    onToggle: () => setState(() => _hiddenOpen = !_hiddenOpen),
                    hidden: hidden,
                    snapshot: snap,
                  ),
                ],
                const SizedBox(height: AppSpace.md),
                FilledButton(
                  onPressed: () => CategoryFormSheet.open(context, kind: _kind),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(l.addCategory),
                ),
              ],
            ),
    );
  }
}

/// Satu kategori utama: tahan lalu geser untuk mengurutkan, ketuk untuk
/// mengubah (subkategori diatur di lembar ubah).
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    super.key,
    required this.index,
    required this.category,
    required this.snapshot,
  });

  final int index;
  final Category category;
  final MoneySnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final budget = snapshot.budgetFor(
      category.id,
      snapshot.periodKeyOf(DateTime.now()),
    );
    final subs = snapshot.childrenOf(category.id, includeHidden: true);
    final parts = [
      if (subs.isNotEmpty) l.subcategoryCount(subs.length),
      if (budget > 0) l.categoryBudgetMeta(rupiah(budget)),
    ];
    final meta = parts.isEmpty
        ? [
            if (category.systemKey != null) l.categorySystemBadge,
            l.walletTxCount(_txCount(snapshot, category.id)),
          ].join(' · ')
        : parts.join(' · ');

    return ReorderableDelayedDragStartListener(
      index: index,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => CategoryFormSheet.open(
            context,
            kind: category.kind,
            existing: category,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.sm,
            ),
            child: Row(
              children: [
                CategoryBadge(category: category, size: 40, solid: true),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FitText(
                        categoryLabel(l, category),
                        style: const TextStyle(
                          fontSize: AppFontSize.bodyLg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        meta,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSize.meta,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Icon(Icons.chevron_right, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kotak "Disembunyikan (n)" yang bisa dibuka-tutup.
class _HiddenBox extends StatelessWidget {
  const _HiddenBox({
    required this.open,
    required this.onToggle,
    required this.hidden,
    required this.snapshot,
  });

  final bool open;
  final VoidCallback onToggle;
  final List<Category> hidden;
  final MoneySnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Material(
      color: c.subtle,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.hiddenCategoriesTitle(hidden.length),
                      style: TextStyle(
                        fontSize: AppFontSize.body,
                        color: c.muted,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: AppMotion.short,
                    curve: AppMotion.curve,
                    child: Icon(Icons.expand_more, color: c.muted),
                  ),
                ],
              ),
            ),
          ),
          if (open) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.xs,
              ),
              child: Text(
                l.hiddenCategoriesHint,
                style: TextStyle(fontSize: AppFontSize.meta, color: c.muted),
              ),
            ),
            for (final cat in hidden)
              _HiddenRow(category: cat, snapshot: snapshot),
            const SizedBox(height: AppSpace.sm),
          ],
        ],
      ),
    );
  }
}

class _HiddenRow extends ConsumerWidget {
  const _HiddenRow({required this.category, required this.snapshot});

  final Category category;
  final MoneySnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final name = categoryLabel(l, category);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => CategoryFormSheet.open(
                context,
                kind: category.kind,
                existing: category,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.colors.muted,
                      ),
                    ),
                    Text(
                      l.walletTxCount(_txCount(snapshot, category.id)),
                      style: t.bodySmall?.copyWith(color: context.colors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          OutlinedButton(
            onPressed: () async {
              await ref
                  .read(moneyRepositoryProvider)
                  .setCategoryHidden(category.id, false);
              if (context.mounted) {
                showMascotSnackBar(
                  context,
                  MascotPose.senang,
                  l.toastCategoryShown(name),
                );
              }
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: context.colors.surface,
            ),
            child: Text(l.showCategory),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet tambah / ubah kategori, plus sembunyikan, gabungkan, hapus.
class CategoryFormSheet extends ConsumerStatefulWidget {
  const CategoryFormSheet({
    super.key,
    required this.kind,
    this.existing,
    this.parent,
  });

  final String kind;
  final Category? existing;

  /// Terisi = form subkategori (warna ikut induk).
  final Category? parent;

  static Future<void> open(
    BuildContext context, {
    required String kind,
    Category? existing,
    Category? parent,
  }) {
    return showAppSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          CategoryFormSheet(kind: kind, existing: existing, parent: parent),
    );
  }

  @override
  ConsumerState<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<CategoryFormSheet> {
  final _name = TextEditingController();
  late String _color;
  String? _icon;
  bool _showNameError = false;

  Category? get _existing => widget.existing;
  bool get _isSystem => _existing?.systemKey != null;
  Category? get _parent => widget.parent;

  @override
  void initState() {
    super.initState();
    final e = _existing;
    _color = widget.parent?.color ?? e?.color ?? categoryPalette[6];
    _icon = categoryIcons.containsKey(e?.icon) ? e!.icon : null;
    if (e != null) _name.text = e.name;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done(String message) {
    if (!mounted) return;
    Navigator.of(context).pop();
    showMascotSnackBar(context, MascotPose.senang, message);
  }

  Future<void> _save() async {
    final l = context.l10n;
    if (!_isSystem && _name.text.trim().isEmpty) {
      setState(() => _showNameError = true);
      return;
    }
    final repo = ref.read(moneyRepositoryProvider);
    final e = _existing;
    if (e == null) {
      await repo.addCategory(
        kind: widget.kind,
        name: _name.text,
        color: _color,
        icon: _icon,
        parentId: _parent?.id,
      );
    } else {
      await repo.updateCategory(
        id: e.id,
        name: _isSystem ? null : _name.text,
        color: _color,
        icon: _icon,
      );
    }
    _done(l.toastCategorySaved);
  }

  Future<void> _toggleHidden(String name) async {
    final l = context.l10n;
    final e = _existing!;
    await ref
        .read(moneyRepositoryProvider)
        .setCategoryHidden(e.id, !e.isArchived);
    _done(
      e.isArchived ? l.toastCategoryShown(name) : l.toastCategoryHidden(name),
    );
  }

  Future<void> _merge(MoneySnapshot snap, String name, int txCount) async {
    final l = context.l10n;
    final e = _existing!;
    // Subkategori boleh digabung ke kategori mana pun (utama atau sub);
    // kategori utama hanya ke kategori utama lain.
    final targets = [
      for (final c in snap.categories.where((c) => c.kind == e.kind)) ...[
        if (c.id != e.id) c,
        if (_parent != null)
          for (final s in snap.childrenOf(c.id))
            if (s.id != e.id) s,
      ],
    ];
    final target = await showAppSheet<Category>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (ctx, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xl,
            AppSpace.xl,
            AppSpace.xl,
            AppSpace.xxl,
          ),
          children: [
            Text(
              l.mergeCategoryTitle(name),
              style: Theme.of(ctx).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              l.mergeCategoryHint(txCount, name),
              style: Theme.of(ctx).textTheme.bodySmall
                  ?.copyWith(color: context.colors.muted),
            ),
            const SizedBox(height: AppSpace.sm),
            for (final c in targets)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CategoryBadge(category: c, size: 32),
                title: Text(
                  categoryPath(l, snap, c),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () => Navigator.pop(ctx, c),
              ),
          ],
        ),
      ),
    );
    if (target == null || !mounted) return;
    final targetName = categoryLabel(l, target);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.mergeConfirmTitle),
        content: Text(l.mergeConfirmBody(txCount, name, targetName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.mergeAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref
        .read(moneyRepositoryProvider)
        .mergeCategory(fromId: e.id, toId: target.id);
    _done(l.toastCategoryMerged(name, targetName));
  }

  Future<void> _delete() async {
    final l = context.l10n;
    await ref.read(moneyRepositoryProvider).deleteCategory(_existing!.id);
    _done(l.toastCategoryDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final snap = ref.watch(moneySnapshotProvider).value;
    final e = _existing;
    final name = e == null ? '' : categoryLabel(l, e);
    final txCount = e == null || snap == null ? 0 : _txCount(snap, e.id);
    final canDelete = e != null && !_isSystem && txCount == 0;
    final raw = hexColor(_color);
    final fg = context.colors.fg(raw);
    final previewName = _isSystem ? name : _name.text.trim();
    final letter = previewName.isEmpty
        ? '?'
        : previewName.characters.first.toUpperCase();
    final parentName = _parent == null ? '' : categoryLabel(l, _parent!);
    final title = _parent != null
        ? (e != null ? l.editSubcategory : l.newSubcategory(parentName))
        : e != null
        ? l.editCategory
        : widget.kind == 'income'
        ? l.newIncomeCategory
        : l.newExpenseCategory;

    final c = context.colors;
    final subs = e == null || _parent != null || snap == null
        ? const <Category>[]
        : snap.childrenOf(e.id, includeHidden: true);

    Future<void> pickIcon() async {
      final picked = await showAppSheet<(String?,)>(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => SheetScroll(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(),
              const SizedBox(height: AppSpace.lg),
              Text(
                '${l.categoryIcon} ${l.optional}',
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpace.md),
              GridView.count(
                crossAxisCount: 6,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                children: [
                  for (final key in [null, ...categoryIcons.keys])
                    _IconChoice(
                      selected: _icon == key,
                      color: fg,
                      tooltip: key == null
                          ? l.categoryIconNone
                          : categoryIconLabel(l, key),
                      onTap: () => Navigator.pop(ctx, (key,)),
                      child: key == null
                          ? Text(
                              letter,
                              style: const TextStyle(
                                fontSize: AppFontSize.title,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : Icon(categoryIcons[key], size: 20),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
      if (picked != null && mounted) setState(() => _icon = picked.$1);
    }

    return SheetScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: AppSpace.lg),
          Text(
            title,
            style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpace.lg),
          TextField(
            controller: _name,
            enabled: !_isSystem,
            autofocus: e == null,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() => _showNameError = false),
            decoration: InputDecoration(
              labelText: l.categoryName,
              hintText: l.categoryNameHint,
              errorText: _showNameError ? l.categoryNameRequired : null,
              helperText: _isSystem ? l.systemCategoryNameNote : null,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          if (_parent != null)
            Text(
              l.subcategoryColorNote(parentName),
              style: t.bodySmall?.copyWith(color: c.muted),
            )
          else
            Semantics(
              label: l.categoryColor,
              container: true,
              child: SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final hex in categoryPalette)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: AppSpace.sm,
                        ),
                        child: _ColorDot(
                          color: c.fg(hexColor(hex)),
                          selected: hex == _color,
                          onTap: () => setState(() => _color = hex),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpace.md),
          Material(
            color: c.subtle,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: pickIcon,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.lg,
                  vertical: AppSpace.md,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.soft(raw),
                        shape: BoxShape.circle,
                      ),
                      child: _icon != null
                          ? Icon(categoryIcons[_icon], color: fg, size: 18)
                          : Text(
                              letter,
                              style: TextStyle(
                                color: fg,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Text(
                        '${l.categoryIcon} · '
                        '${_icon == null ? l.categoryIconNone : categoryIconLabel(l, _icon!)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: AppFontSize.bodyLg,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: c.muted),
                  ],
                ),
              ),
            ),
          ),
          if (e != null && _parent == null && snap != null) ...[
            CapsLabel(l.subcategory),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final sub in subs)
                  ChoicePill(
                    label: categoryLabel(l, sub),
                    selected: false,
                    onTap: () => CategoryFormSheet.open(
                      context,
                      kind: sub.kind,
                      existing: sub,
                      parent: e,
                    ),
                  ),
                ChoicePill(
                  label: '+ ${l.addSubcategory}',
                  selected: false,
                  onTap: () =>
                      CategoryFormSheet.open(context, kind: e.kind, parent: e),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpace.lg),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(l.save),
          ),
          if (e != null && snap != null) ...[
            const SizedBox(height: AppSpace.sm),
            TextButton(
              onPressed: () => _toggleHidden(name),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
              ),
              child: Text(e.isArchived ? l.showInForm : l.hideFromForm),
            ),
            TextButton(
              onPressed: () => _merge(snap, name, txCount),
              style: TextButton.styleFrom(
                foregroundColor: c.ink,
                minimumSize: const Size.fromHeight(44),
              ),
              child: Text(l.mergeCategory),
            ),
            if (canDelete)
              TextButton(
                onPressed: _delete,
                style: TextButton.styleFrom(
                  foregroundColor: c.expense,
                  minimumSize: const Size.fromHeight(44),
                ),
                child: Text(l.deleteCategory),
              )
            else
              Text(
                _isSystem
                    ? l.deleteSystemCategoryHint
                    : l.deleteUsedCategoryHint(txCount),
                textAlign: TextAlign.center,
                style: t.bodySmall?.copyWith(color: c.muted),
              ),
          ],
        ],
      ),
    );
  }
}

/// Satu lingkaran warna kategori.
class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(AppSpace.xxs),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? context.colors.ink : Colors.transparent,
              width: 2,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

/// Satu kotak di pemilih ikon kategori.
class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.selected,
    required this.color,
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        selected: selected,
        button: true,
        label: tooltip,
        child: Material(
          color: selected ? context.colors.soft(color) : context.colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(
              color: selected ? color : context.colors.line,
              width: 2,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: IconTheme.merge(
              data: IconThemeData(
                color: selected ? color : context.colors.muted,
              ),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: selected ? color : context.colors.muted,
                ),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
