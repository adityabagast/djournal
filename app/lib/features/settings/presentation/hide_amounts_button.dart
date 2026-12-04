import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/widgets/common.dart';
import '../providers/settings_providers.dart';

/// Ikon mata untuk menyembunyikan/menampilkan nominal di seluruh app.
/// Target sentuh 44 px, label dibacakan pembaca layar.
class HideAmountsButton extends ConsumerWidget {
  const HideAmountsButton({super.key, required this.color, this.background});

  final Color color;
  final Color? background;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hide = ref.watch(hideAmountsProvider).value ?? false;
    return IconButton(
      tooltip: hide ? l.showAmounts : l.hideAmounts,
      isSelected: hide,
      onPressed: () => ref
          .read(settingsRepositoryProvider)
          .set('hide_amounts', (!hide).toString()),
      style: IconButton.styleFrom(
        backgroundColor: background,
        minimumSize: const Size.square(44),
        fixedSize: const Size.square(44),
        padding: EdgeInsets.zero,
      ),
      icon: Icon(Icons.visibility_outlined, size: 20, color: color),
      selectedIcon: Icon(Icons.visibility_off_outlined, size: 20, color: color),
    );
  }
}
