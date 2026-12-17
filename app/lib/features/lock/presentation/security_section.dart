import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../providers/lock_controller.dart';
import '../../../providers.dart';
import '../../../core/widgets/common.dart';
import 'pin_setup_screen.dart';
import '../../../core/tokens.dart';

/// Bagian "Keamanan" di Pengaturan: PIN, biometrik, kunci sekarang, sembunyikan nominal.
class SecuritySection extends ConsumerWidget {
  const SecuritySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lock = ref.watch(lockProvider);
    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;
    final controller = ref.read(lockProvider.notifier);
    final c = context.colors;
    const titleStyle = TextStyle(fontWeight: FontWeight.w500);
    final subStyle = TextStyle(fontSize: AppFontSize.meta, color: c.muted);

    Future<void> togglePin(bool on) async {
      if (on) {
        await PinSetupScreen.open(context);
      } else if (await PinVerifyScreen.open(context) == true) {
        await controller.disablePin();
      }
    }

    Future<void> changePin() async {
      if (await PinVerifyScreen.open(context) != true || !context.mounted) {
        return;
      }
      await PinSetupScreen.open(context);
    }

    Future<void> toggleBiometric(bool on) async {
      // Pastikan sensor benar-benar bisa dipakai sebelum diaktifkan.
      if (on && !await controller.authenticateBiometric(l.biometricReason)) {
        return;
      }
      await controller.setBiometric(on);
    }

    const cardPadding = EdgeInsets.symmetric(
      horizontal: AppSpace.xs,
      vertical: AppSpace.sm,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: cardPadding,
          child: Column(
            children: [
              SwitchListTile(
                value: lock.pinEnabled,
                onChanged: lock.loading ? null : togglePin,
                title: Text(l.lockWithPin, style: titleStyle),
                subtitle: Text(l.lockWithPinSub, style: subStyle),
                activeThumbColor: c.onPrimary,
                activeTrackColor: c.primary,
              ),
              SwitchListTile(
                value: lock.biometricEnabled,
                onChanged: lock.pinEnabled && lock.biometricAvailable
                    ? toggleBiometric
                    : null,
                title: Text(l.unlockWithBiometric, style: titleStyle),
                subtitle: Text(
                  lock.biometricAvailable
                      ? l.unlockWithBiometricSub
                      : l.biometricUnavailable,
                  style: subStyle,
                ),
                activeThumbColor: c.onPrimary,
                activeTrackColor: c.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
        AppCard(
          padding: cardPadding,
          child: SwitchListTile(
            value: hideAmounts,
            onChanged: (on) => ref
                .read(settingsRepositoryProvider)
                .set('hide_amounts', on.toString()),
            title: Text(l.hideAmounts, style: titleStyle),
            subtitle: Text(l.hideAmountsSub, style: subStyle),
            activeThumbColor: c.onPrimary,
            activeTrackColor: c.primary,
          ),
        ),
        if (lock.pinEnabled) ...[
          const SizedBox(height: AppSpace.md),
          OutlinedButton(
            onPressed: changePin,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: c.surface,
              foregroundColor: c.ink,
            ),
            child: Text(l.changePin),
          ),
          const SizedBox(height: AppSpace.md),
          FilledButton(
            onPressed: controller.lockNow,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(l.lockNow),
          ),
        ],
      ],
    );
  }
}
