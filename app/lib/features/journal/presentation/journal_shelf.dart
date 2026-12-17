import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../providers.dart';
import '../../money/domain/money_snapshot.dart';
import '../data/journal_repository.dart';
import '../domain/journal_books.dart';
import '../domain/tx_links.dart';
import 'entry_rows.dart';

/// Warna `#RRGGBB` → [Color]; null kalau tidak sah.
Color? hexColor(String? hex) {
  if (hex == null || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}

/// Nama buku yang tampil: [name] atau "Jurnal Harian".
String bookTitle(BuildContext context, String? name) =>
    (name == null || name.isEmpty) ? context.l10n.journalDailyBook : name;

/// Warna sampul dan tulisannya untuk buku [book] (null = Jurnal Harian).
(Color, Color) bookCoverColors(BuildContext context, JournalBook? book) {
  final c = context.colors;
  final bg = hexColor(book?.color);
  if (book == null) return (c.bookCover, c.bookInk);
  final cover = bg ?? hexColor(bookColors.first)!;
  final ink = cover.computeLuminance() > 0.45 ? c.bookInk : Colors.white;
  return (cover, ink);
}

/// Rak buku (R.6): Jurnal Harian, buku buatan user, lalu "Buku baru".
/// [selected]: null = semua, '' = Jurnal Harian, selain itu nama buku.
class JournalBookshelf extends StatelessWidget {
  const JournalBookshelf({
    super.key,
    required this.books,
    required this.counts,
    required this.selected,
    required this.onSelect,
    required this.onNewBook,
  });

  final List<JournalBook> books;

  /// Jumlah catatan per buku; kunci '' = Jurnal Harian.
  final Map<String, int> counts;
  final String? selected;
  final ValueChanged<String?> onSelect;
  final VoidCallback onNewBook;

  static const coverWidth = 104.0;
  static const coverHeight = 160.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    Widget book(JournalBook? b) {
      final key = b?.name ?? '';
      return _BookTile(
        book: b,
        label: b == null ? l.journalDailyLabel : null,
        caption: l.journalBookEntries(counts[key] ?? 0),
        selected: selected == key,
        onTap: () => onSelect(selected == key ? null : key),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: coverHeight + 30 * scale,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              book(null),
              for (final b in books) ...[
                const SizedBox(width: AppSpace.md),
                book(b),
              ],
              const SizedBox(width: AppSpace.md),
              _NewBookTile(onTap: onNewBook),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: c.shelf,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        ),
      ],
    );
  }
}

class _BookTile extends StatelessWidget {
  const _BookTile({
    required this.book,
    required this.label,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  final JournalBook? book;
  final String? label;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (cover, ink) = bookCoverColors(context, book);
    final name = bookTitle(context, book?.name);
    return SizedBox(
      width: JournalBookshelf.coverWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            selected: selected,
            label: name,
            excludeSemantics: true,
            child: Material(
              color: cover,
              shape: RoundedRectangleBorder(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(AppRadius.sm),
                  right: Radius.circular(AppRadius.lg),
                ),
                side: selected
                    ? BorderSide(color: c.ink, width: 2.5)
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: SizedBox(
                  height: JournalBookshelf.coverHeight,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (label != null)
                          Text(
                            label!.toUpperCase(),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: AppFontSize.caption,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: ink.withValues(alpha: 0.75),
                            ),
                          ),
                        // Huruf besar: judul mengecil di sisa ruang sampul.
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: Text(
                              name,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: journalStyle(
                                context,
                                size: AppFontSize.title,
                                weight: FontWeight.w700,
                                color: ink,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSize.caption,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? c.ink : c.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _NewBookTile extends StatelessWidget {
  const _NewBookTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    return SizedBox(
      width: JournalBookshelf.coverWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: l.journalNewBook,
            excludeSemantics: true,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: CustomPaint(
                painter: DashedRRectPainter(color: c.faint),
                child: SizedBox(
                  height: JournalBookshelf.coverHeight,
                  width: double.infinity,
                  child: Icon(Icons.add_rounded, size: 28, color: c.muted),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            l.journalNewBook,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: AppFontSize.caption, color: c.muted),
          ),
        ],
      ),
    );
  }
}

/// Lembar "Buku baru": nama + warna sampul.
class NewBookSheet extends ConsumerStatefulWidget {
  const NewBookSheet({super.key});

  /// Hasil: nama buku yang dibuat.
  static Future<String?> show(BuildContext context) => showAppSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const NewBookSheet(),
  );

  @override
  ConsumerState<NewBookSheet> createState() => _NewBookSheetState();
}

class _NewBookSheetState extends ConsumerState<NewBookSheet> {
  final _name = TextEditingController();
  String _color = bookColors.first;
  bool _error = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final ok = await saveNewJournalBook(
      ref.read(settingsRepositoryProvider),
      ref.read(journalBooksProvider),
      JournalBook(name: name, color: _color),
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _error = true);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return SheetScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          const SizedBox(height: AppSpace.lg),
          Text(
            l.journalNewBook,
            style: const TextStyle(
              fontSize: AppFontSize.heading,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          TextField(
            key: const Key('bookName'),
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() => _error = false),
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: l.journalBookName,
              hintText: l.journalBookNameHint,
              errorText: _error ? l.journalBookTaken : null,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            l.journalBookColor,
            style: TextStyle(fontSize: AppFontSize.meta, color: c.muted),
          ),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final hex in bookColors)
                Semantics(
                  button: true,
                  selected: hex == _color,
                  label: hex,
                  excludeSemantics: true,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => _color = hex),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: hexColor(hex),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: hex == _color ? c.ink : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: hex == _color
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 20,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.xxl),
          FilledButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
    );
  }
}

/// Lembar pilih buku untuk catatan. Hasil: (nama buku | null = Jurnal
/// Harian); `null` hasil = batal.
class BookPickerSheet extends ConsumerWidget {
  const BookPickerSheet({super.key, required this.current});

  final String? current;

  static Future<(String?,)?> show(BuildContext context, String? current) =>
      showAppSheet<(String?,)>(
        context: context,
        isScrollControlled: true,
        builder: (_) => BookPickerSheet(current: current),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final books = ref.watch(journalBooksProvider);
    Widget row(JournalBook? b) {
      final (cover, _) = bookCoverColors(context, b);
      final on = b?.name == current;
      return ListTile(
        minTileHeight: 52,
        leading: Container(
          width: 20,
          height: 28,
          decoration: BoxDecoration(
            color: cover,
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
        ),
        title: Text(bookTitle(context, b?.name)),
        trailing: on
            ? Icon(Icons.check_rounded, color: context.colors.primary)
            : null,
        selected: on,
        onTap: () => Navigator.of(context).pop((b?.name,)),
      );
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                AppSpace.lg,
                AppSpace.xl,
                AppSpace.sm,
              ),
              child: Text(
                l.journalPickBook,
                style: const TextStyle(
                  fontSize: AppFontSize.heading,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            row(null),
            for (final b in books) row(b),
            ListTile(
              minTileHeight: 52,
              leading: const Icon(Icons.add_rounded),
              title: Text(l.journalNewBook),
              onTap: () async {
                final name = await NewBookSheet.show(context);
                if (name != null && context.mounted) {
                  Navigator.of(context).pop((name,));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Chip buku di bar atas catatan (R.7/R.10): kotak warna sampul + nama.
class BookChip extends ConsumerWidget {
  const BookChip({super.key, required this.book, this.onTap});

  final String? book;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    // Jurnal Harian tidak perlu daftar buku (warna sampul bawaan).
    final b = book == null
        ? null
        : ref
                  .watch(storedJournalBooksProvider)
                  .value
                  ?.where((x) => x.name == book)
                  .firstOrNull ??
              JournalBook(name: book!);
    final (cover, _) = bookCoverColors(context, b);
    return Material(
      color: c.surface,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 14,
                  decoration: BoxDecoration(
                    color: cover,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Flexible(
                  child: Text(
                    bookTitle(context, book),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSize.body,
                      fontWeight: FontWeight.w500,
                      color: c.ink,
                    ),
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: AppSpace.xxs),
                  Icon(Icons.expand_more_rounded, size: 16, color: c.muted),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Jam entri: "08.15" di bahasa Indonesia, "08:15" di bahasa Inggris.
String entryClock(BuildContext context, String? hhmm) {
  if (hhmm == null) return '';
  return context.localeTag.startsWith('id') ? hhmm.replaceAll(':', '.') : hhmm;
}

/// Kartu entri di linimasa jurnal (R.6): jam monospace di kiri, tulisan
/// monospace, foto pertama, dan chip transaksi yang disebut catatan.
class JournalEntryCard extends ConsumerWidget {
  const JournalEntryCard({
    super.key,
    required this.entry,
    required this.snapshot,
    required this.onTap,
  });

  final JournalEntry entry;
  final MoneySnapshot? snapshot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l = context.l10n;
    final hide = ref.watch(hideAmountsProvider).value ?? false;
    final attachments =
        ref.watch(entryAttachmentsMapProvider)[entry.id] ?? const [];
    final photo = attachments
        .map((a) => a.localPath)
        .whereType<String>()
        .firstOrNull;
    final headline = headlineOf(entry);
    final title = entry.title?.trim();
    final body = entry.body?.trim();
    final text = [
      if (title != null && title.isNotEmpty) title,
      if (body != null && body.isNotEmpty) body,
    ].join('\n');
    final txs = snapshot == null
        ? const <MoneyTx>[]
        : txForEntry(snapshot!.onDate(entry.entryDate), entry);
    final tags = entryTags(entry);
    final hasAudio = entry.audioPath?.isNotEmpty == true;

    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(44),
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    entryClock(context, entry.entryTime),
                    style: journalStyle(
                      context,
                      size: AppFontSize.caption,
                      color: c.muted,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (photo != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: SizedBox(
                          height: 120,
                          width: double.infinity,
                          child: Image.file(
                            File(photo),
                            fit: BoxFit.cover,
                            cacheWidth: 600,
                            errorBuilder: (_, _, _) => ColoredBox(
                              color: c.subtle,
                              child: Icon(
                                Icons.broken_image_rounded,
                                color: c.muted,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                    ],
                    Text(
                      text.isEmpty
                          ? headlineTitle(context, entry, headline)
                          : text,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: journalStyle(context, size: AppFontSize.bodyLg),
                    ),
                    if (txs.isNotEmpty || tags.isNotEmpty || hasAudio) ...[
                      const SizedBox(height: AppSpace.sm),
                      Wrap(
                        spacing: AppSpace.xs,
                        runSpacing: AppSpace.xs,
                        children: [
                          if (hasAudio)
                            Pill(
                              l.voiceNote,
                              icon: Icons.mic_none_rounded,
                              dense: true,
                              background: c.primarySoft,
                              foreground: c.onPrimarySoft,
                            ),
                          for (final t in txs)
                            Pill(
                              [
                                signedRupiah(
                                  t.type == 'income' ? t.amount : -t.amount,
                                  hide: hide,
                                ),
                                ?_txWord(t),
                              ].join(' · '),
                              dense: true,
                              background: t.type == 'income'
                                  ? c.primarySoft
                                  : c.dangerSoft,
                              foreground: t.type == 'income'
                                  ? c.onPrimarySoft
                                  : c.onDangerSoft,
                            ),
                          for (final tag in tags)
                            Pill(
                              '#$tag',
                              dense: true,
                              background: c.subtle,
                              foreground: c.muted,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String? _txWord(MoneyTx t) {
    final note = t.note?.trim();
    if (note == null || note.isEmpty) return null;
    return note.toLowerCase();
  }
}

/// Jumlah catatan per buku; kunci '' = Jurnal Harian.
Map<String, int> bookCounts(Iterable<JournalEntry> entries) {
  final out = <String, int>{};
  for (final e in entries) {
    out.update(entryBook(e) ?? '', (n) => n + 1, ifAbsent: () => 1);
  }
  return out;
}

/// Catatan di buku [selected] (null = semua, '' = Jurnal Harian).
bool inBook(JournalEntry e, String? selected) =>
    selected == null || (entryBook(e) ?? '') == selected;

/// Teks sederhana untuk dibagikan/disalin: tanggal, judul, isi, tag.
String entryShareText(BuildContext context, JournalEntry e) => [
  [dayLabel(context, e.entryDate), ?e.entryTime].join(' · '),
  if (e.title?.trim().isNotEmpty == true) e.title!.trim(),
  if (e.body?.trim().isNotEmpty == true) e.body!.trim(),
  if (entryTags(e).isNotEmpty) entryTags(e).map((t) => '#$t').join(' '),
].join('\n\n');

/// Jumlah kata di [text].
int wordCount(String text) => RegExp(r'\S+').allMatches(text).length;
