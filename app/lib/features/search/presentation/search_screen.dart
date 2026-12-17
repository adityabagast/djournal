import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/mascot.dart';
import '../../../providers.dart';
import '../../journal/data/journal_repository.dart';
import '../../journal/presentation/entry_form_screen.dart';
import '../../money/domain/money_snapshot.dart';
import '../../money/presentation/money_widgets.dart';
import '../../money/presentation/tx_form_screen.dart';
import '../data/search.dart';

/// Kunci app_settings (lokal) untuk pencarian terakhir.
const _recentKey = 'search_recent';
const _maxRecent = 5;

final _recentSearchesProvider = StreamProvider<List<String>>(
  (ref) => ref
      .watch(settingsRepositoryProvider)
      .watch(_recentKey)
      .map(
        (v) => v == null ? const [] : (jsonDecode(v) as List).cast<String>(),
      ),
);

/// Tombol kaca pembesar di kepala halaman Jurnal.
class SearchButton extends StatelessWidget {
  const SearchButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      tooltip: context.l10n.search,
      onPressed: () => SearchScreen.open(context),
      style: IconButton.styleFrom(
        side: BorderSide.none,
        minimumSize: const Size(44, 44),
      ),
      icon: const Icon(Icons.search, size: 22),
    );
  }
}

/// Pencarian jurnal dan transaksi.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.scope = SearchScope.all});

  /// Cakupan awal (dari Riwayat: transaksi).
  final SearchScope scope;

  static Future<void> open(
    BuildContext context, {
    SearchScope scope = SearchScope.all,
  }) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => SearchScreen(scope: scope)));

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _query = TextEditingController();
  late SearchScope _scope = widget.scope;
  SearchPeriod _period = SearchPeriod.all;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _setQuery(String text) {
    _query.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
  }

  /// Simpan ke pencarian terakhir (paling baru di atas).
  Future<void> _remember() async {
    final text = _query.text.trim();
    if (text.isEmpty) return;
    final recent = ref.read(_recentSearchesProvider).value ?? const [];
    final next = [
      text,
      ...recent.where((r) => r.toLowerCase() != text.toLowerCase()),
    ].take(_maxRecent).toList();
    await ref
        .read(settingsRepositoryProvider)
        .set(_recentKey, jsonEncode(next));
  }

  Future<void> _open(SearchHit hit) async {
    await _remember();
    if (!mounted) return;
    if (hit.entry != null) {
      await EntryFormScreen.open(context, existing: hit.entry);
    } else {
      await TxFormScreen.open(context, existing: hit.tx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final money = ref.watch(moneySnapshotProvider).value;
    final entries = ref.watch(journalEntriesProvider).value ?? const [];
    final query = _query.text.trim();

    final Widget body;
    if (money == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (query.isEmpty) {
      body = _StartView(
        entries: entries,
        money: money,
        onPick: (text) {
          _setQuery(text);
          _remember();
        },
      );
    } else {
      final results = searchAll(
        query: query,
        entries: entries,
        money: money,
        categoryName: (c) => categoryPath(l, money, c),
        transferLabel: l.transfer,
        scope: _scope,
        period: _period,
      );
      body = results.hits.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(AppSpace.xl),
              children: [
                MascotEmpty(
                  pose: MascotPose.mencari,
                  tint: MascotTint.sky,
                  title: l.searchNotFound,
                  message: _period == SearchPeriod.all
                      ? l.searchNotFoundBody(query)
                      : l.searchNotFoundPeriodBody(query),
                  size: 140,
                ),
              ],
            )
          : _Results(
              results: results,
              money: money,
              terms: searchTerms(query),
              onOpen: _open,
            );
    }

    final periods = [
      (SearchPeriod.all, l.periodAll),
      (SearchPeriod.thisMonth, l.periodThisMonth),
      (SearchPeriod.threeMonths, l.periodThreeMonths),
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 68,
        titleSpacing: AppSpace.lg,
        title: Row(
          children: [
            const BackButton(),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: TextField(
                controller: _query,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _remember(),
                style: TextStyle(fontSize: AppFontSize.bodyLg, color: c.ink),
                decoration: InputDecoration(
                  hintText: l.searchHint,
                  filled: true,
                  fillColor: c.surface,
                  isDense: true,
                  prefixIcon: query.isEmpty
                      ? Icon(Icons.search, color: c.muted)
                      : null,
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l.clearText,
                          onPressed: () => _setQuery(''),
                          icon: const Icon(Icons.close, size: 20),
                        ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.md,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide(color: c.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide(color: c.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide(color: c.primary, width: 1.5),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: const [SizedBox(width: AppSpace.lg)],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.xs,
              AppSpace.lg,
              AppSpace.sm,
            ),
            child: Row(
              spacing: AppSpace.sm,
              children: [
                for (final (s, text) in [
                  (SearchScope.all, l.searchScopeAll),
                  (SearchScope.transactions, l.searchScopeTx),
                  (SearchScope.journal, l.navJournal),
                ])
                  _FilterChip(
                    label: text,
                    selected: _scope == s,
                    onTap: () => setState(() => _scope = s),
                  ),
                PopupMenuButton<SearchPeriod>(
                  tooltip: l.searchPeriod,
                  initialValue: _period,
                  onSelected: (p) => setState(() => _period = p),
                  itemBuilder: (_) => [
                    for (final (p, text) in periods)
                      PopupMenuItem(value: p, child: Text(text)),
                  ],
                  child: _FilterChip(
                    label: periods.firstWhere((p) => p.$1 == _period).$2,
                    selected: false,
                    soft: true,
                    trailing: Icons.arrow_drop_down_rounded,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: body,
    );
  }
}

/// Chip filter: terpilih hijau penuh; [soft] untuk pilihan periode.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    this.onTap,
    this.soft = false,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool soft;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = selected
        ? c.primary
        : soft
        ? c.primarySoft
        : c.surface;
    final fg = selected
        ? c.onPrimary
        : soft
        ? c.onPrimarySoft
        : c.ink;
    final body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpace.lg,
          right: trailing == null ? AppSpace.lg : AppSpace.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: AppFontSize.body,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
            if (trailing != null) Icon(trailing, size: 20, color: fg),
          ],
        ),
      ),
    );
    final chip = Material(
      color: bg,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? body : InkWell(onTap: onTap, child: body),
    );
    return onTap == null
        ? chip
        : Semantics(button: true, selected: selected, child: chip);
  }
}

/// Sebelum mengetik: pencarian terakhir dan saran (tag, kategori, dompet).
class _StartView extends ConsumerWidget {
  const _StartView({
    required this.entries,
    required this.money,
    required this.onPick,
  });

  final List<JournalEntry> entries;
  final MoneySnapshot money;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final recent = ref.watch(_recentSearchesProvider).value ?? const [];

    // Saran: tag dan kategori yang paling sering dipakai, plus dompet.
    final tagCount = <String, int>{};
    for (final e in entries) {
      for (final tag in entryTags(e)) {
        tagCount[tag] = (tagCount[tag] ?? 0) + 1;
      }
    }
    final catCount = <String, int>{};
    for (final tx in money.transactions) {
      if (tx.categoryId case final id?) catCount[id] = (catCount[id] ?? 0) + 1;
    }
    List<K> top<K>(Map<K, int> counts, int n) =>
        (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
            .take(n)
            .map((e) => e.key)
            .toList();
    final suggestions = <(String label, String query, Color color)>[
      for (final tag in top(tagCount, 3))
        ('#$tag', tag, context.colors.primary),
      for (final id in top(catCount, 3))
        if (money.categoryById[id] case final c?)
          (
            categoryLabel(l, c),
            categoryLabel(l, c),
            context.colors.fg(hexColor(c.color)),
          ),
      for (final w in money.wallets.take(2))
        (w.name, w.name, context.colors.muted),
    ];

    Widget sectionTitle(String text, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.xs, 0, 0, AppSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: t.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: context.colors.muted,
                fontSize: AppFontSize.body,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.lg,
        AppSpace.xxxl,
      ),
      children: [
        if (recent.isNotEmpty) ...[
          sectionTitle(
            l.recentSearches,
            trailing: TextButton(
              onPressed: () =>
                  ref.read(settingsRepositoryProvider).remove(_recentKey),
              child: Text(l.clearRecentSearches),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
            child: Column(
              children: [
                for (final (i, r) in recent.indexed)
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.history, color: context.colors.muted),
                    title: Text(r, style: t.bodyMedium),
                    trailing: Icon(
                      Icons.north_west,
                      size: 16,
                      color: context.colors.faint,
                    ),
                    shape: i < recent.length - 1
                        ? Border(
                            bottom: BorderSide(color: context.colors.divider),
                          )
                        : null,
                    onTap: () => onPick(r),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),
        ],
        if (suggestions.isNotEmpty) ...[
          sectionTitle(l.trySearching),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, query, color) in suggestions)
                ActionChip(
                  label: Text(label, overflow: TextOverflow.ellipsis),
                  onPressed: () => onPick(query),
                  backgroundColor: context.colors.soft(color),
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  labelStyle: TextStyle(
                    fontSize: AppFontSize.body,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Teks dengan bagian yang cocok disorot.
List<TextSpan> _highlighted(String text, List<String> terms, Color highlight) {
  final lower = text.toLowerCase();
  final marks = List.filled(text.length, false);
  for (final term in terms) {
    if (term.isEmpty) continue;
    var i = lower.indexOf(term);
    while (i != -1) {
      for (var k = i; k < i + term.length && k < marks.length; k++) {
        marks[k] = true;
      }
      i = lower.indexOf(term, i + term.length);
    }
  }
  final spans = <TextSpan>[];
  var start = 0;
  for (var i = 1; i <= text.length; i++) {
    if (i == text.length || marks[i] != marks[start]) {
      spans.add(
        TextSpan(
          text: text.substring(start, i),
          style: marks[start] ? TextStyle(backgroundColor: highlight) : null,
        ),
      );
      start = i;
    }
  }
  return spans;
}

/// Potongan isi di sekitar kata pertama yang cocok, supaya sorotannya
/// kelihatan walau isinya panjang.
String _snippet(String body, List<String> terms) {
  final flat = body.replaceAll(RegExp(r'\s+'), ' ').trim();
  final lower = flat.toLowerCase();
  final hit = terms
      .map(lower.indexOf)
      .where((i) => i >= 0)
      .fold<int?>(null, (a, b) => a == null || b < a ? b : a);
  if (hit == null || hit < 60) return flat;
  final from = flat.lastIndexOf(' ', hit - 30);
  return '…${flat.substring(from < 0 ? hit - 30 : from + 1)}';
}

/// Hasil dikelompokkan: transaksi dulu (satu kartu), lalu jurnal (satu
/// kartu per catatan, huruf mesin tik).
class _Results extends ConsumerWidget {
  const _Results({
    required this.results,
    required this.money,
    required this.terms,
    required this.onOpen,
  });

  final SearchResults results;
  final MoneySnapshot money;
  final List<String> terms;
  final ValueChanged<SearchHit> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;
    final txs = [
      for (final h in results.hits)
        if (h.tx != null) h,
    ];
    final notes = [
      for (final h in results.hits)
        if (h.entry != null) h,
    ];
    final txTitle = [
      l.searchScopeTx,
      if (results.expense > 0)
        l.searchSumOut(rupiah(results.expense, hide: hideAmounts)),
      if (results.income > 0)
        l.searchSumIn(rupiah(results.income, hide: hideAmounts)),
    ].join(' · ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.lg,
        AppSpace.xxxl,
      ),
      children: [
        if (txs.isNotEmpty) ...[
          CapsLabel(txTitle),
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.xs,
            ),
            child: Column(
              children: [
                for (final hit in txs)
                  _TxHitRow(
                    hit: hit,
                    money: money,
                    terms: terms,
                    onTap: () => onOpen(hit),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
        ],
        if (notes.isNotEmpty) ...[
          CapsLabel(
            '${l.navJournal} · ${l.searchCountEntries(results.entryCount)}',
          ),
          for (final hit in notes) ...[
            _EntryHitCard(hit: hit, terms: terms, onTap: () => onOpen(hit)),
            const SizedBox(height: AppSpace.md),
          ],
        ],
      ],
    );
  }
}

String _shortDate(BuildContext context, String date) =>
    DateFormat('d MMM', context.localeTag).format(parseLocalDate(date));

class _TxHitRow extends ConsumerWidget {
  const _TxHitRow({
    required this.hit,
    required this.money,
    required this.terms,
    required this.onTap,
  });

  final SearchHit hit;
  final MoneySnapshot money;
  final List<String> terms;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;
    final tx = hit.tx!;
    final category = money.categoryById[tx.categoryId];
    final isTransfer = tx.type == 'transfer';
    final isOut = tx.type == 'expense';
    final wallet = money.walletById[tx.walletId]?.name ?? '?';
    final title =
        tx.note ??
        (isTransfer
            ? l.transfer
            : category == null
            ? ''
            : categoryLabel(l, category));
    final meta = [
      _shortDate(context, tx.localDate),
      if (isTransfer)
        // Poppins tidak punya karakter panah, jadi pakai kata "ke".
        '$wallet ${l.transferTo.toLowerCase()} '
            '${money.walletById[tx.toWalletId]?.name ?? '?'}'
      else
        wallet,
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
        child: Row(
          children: [
            isTransfer
                ? const TransferBadge(size: 36)
                : CategoryBadge(category: category, size: 36),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(children: _highlighted(title, terms, c.highlight)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSize.bodyLg,
                      fontWeight: FontWeight.w500,
                      color: c.ink,
                    ),
                  ),
                  Text.rich(
                    TextSpan(children: _highlighted(meta, terms, c.highlight)),
                    maxLines: 1,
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
            Text(
              hideAmounts
                  ? maskedRupiah
                  : (isTransfer
                        ? rupiah(tx.amount)
                        : '${isOut ? '−' : '+'}${rupiah(tx.amount)}'),
              style: TextStyle(
                fontSize: AppFontSize.bodyLg,
                fontWeight: FontWeight.w600,
                color: isTransfer
                    ? c.ink
                    : isOut
                    ? c.expense
                    : c.income,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryHitCard extends StatelessWidget {
  const _EntryHitCard({
    required this.hit,
    required this.terms,
    required this.onTap,
  });

  final SearchHit hit;
  final List<String> terms;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final e = hit.entry!;
    final title = e.title?.trim() ?? '';
    final body = e.body?.trim().isNotEmpty == true
        ? _snippet(e.body!, terms)
        : (e.audioTranscript?.trim() ?? '');
    final tags = entryTags(e).map((t) => '#$t').join(' ');
    final meta = [_shortDate(context, e.entryDate), ?e.entryTime].join(' · ');
    final text = [
      if (title.isNotEmpty) title,
      if (body.isNotEmpty) body,
      if (title.isEmpty && body.isEmpty && tags.isNotEmpty) tags,
    ].join('\n');

    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppCard.radius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                meta,
                style: journalStyle(
                  context,
                  size: AppFontSize.meta,
                  color: c.faint,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text.rich(
                TextSpan(children: _highlighted(text, terms, c.highlight)),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: journalStyle(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
