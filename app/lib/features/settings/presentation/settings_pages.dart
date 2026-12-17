import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../providers.dart';
import '../../lock/presentation/security_section.dart';
import '../../money/presentation/budget_screen.dart';
import '../../money/presentation/categories_screen.dart';
import '../../money/presentation/wallets_screen.dart';
import 'about_section.dart';
import 'appearance_section.dart';

/// Kerangka satu halaman di dalam Pengaturan.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BackAppBar(title: title),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.xs,
        AppSpace.xl,
        AppSpace.xxxl,
      ),
      children: children,
    ),
  );
}

/// Pengaturan › Tampilan & bahasa.
class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const AppearancePage()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return SettingsPage(
      title: l.settingsAppearance,
      children: [
        const AppearanceSection(),
        CapsLabel(l.language),
        PillSegments<String>(
          values: const ['id', 'en'],
          labels: const ['Indonesia', 'English'],
          selected: context.localeTag,
          onChanged: (v) =>
              ref.read(settingsRepositoryProvider).set('language', v),
        ),
      ],
    );
  }
}

/// Pengaturan › Keamanan.
class SecurityPage extends StatelessWidget {
  const SecurityPage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const SecurityPage()));

  @override
  Widget build(BuildContext context) => SettingsPage(
    title: context.l10n.security,
    children: const [SecuritySection()],
  );
}

/// Pengaturan › Keuangan: dompet, kategori, budget.
class FinancePage extends StatelessWidget {
  const FinancePage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const FinancePage()));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SettingsPage(
      title: l.navMoney,
      children: [
        SettingsGroup(
          rows: [
            SettingsRow(
              icon: Icons.account_balance_wallet_outlined,
              title: l.manageWallets,
              subtitle: l.manageWalletsSub,
              onTap: () => WalletsScreen.open(context),
            ),
            SettingsRow(
              icon: Icons.category_outlined,
              title: l.manageCategories,
              subtitle: l.categoriesSub,
              onTap: () => CategoriesScreen.open(context),
            ),
            SettingsRow(
              icon: Icons.pie_chart_outline,
              title: l.budget,
              subtitle: l.budgetSubtitle,
              onTap: () => BudgetScreen.open(context),
            ),
          ],
        ),
      ],
    );
  }
}

/// Pengaturan › Versi & update.
class VersionPage extends StatelessWidget {
  const VersionPage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const VersionPage()));

  @override
  Widget build(BuildContext context) => SettingsPage(
    title: context.l10n.settingsVersion,
    children: const [AboutSection(links: false)],
  );
}

/// Beberapa [SettingsRow] dalam satu kartu.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.rows});

  final List<SettingsRow> rows;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
    child: Column(children: rows),
  );
}

/// Satu menu Pengaturan: ikon, judul, dan ringkasan keadaannya.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListTile(
      onTap: onTap,
      minVerticalPadding: AppSpace.sm,
      leading: SoftIcon(icon, size: 40),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: AppFontSize.bodyLg,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: AppFontSize.meta, color: c.muted),
      ),
    );
  }
}
