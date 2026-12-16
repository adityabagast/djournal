import 'package:djournal/features/backup/presentation/drive_job_sheet.dart';
import 'package:djournal/features/backup/providers/drive_job_controller.dart';
import 'package:djournal/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Job extends DriveJobController {
  void emit(DriveJob job) => state = job;
}

void main() {
  testWidgets('sheet mengikuti job: berjalan, selesai, ada file hilang', (
    tester,
  ) async {
    final jobs = _Job();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [driveJobProvider.overrideWith(() => jobs)],
        child: const MaterialApp(
          locale: Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: _Opener()),
        ),
      ),
    );
    await tester.tap(find.byType(TextButton));
    await tester.pump();
    jobs.emit(
      const DriveJob(
        kind: DriveJobKind.restore,
        dataDone: true,
        photos: 1,
        photoTotal: 2,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);

    jobs.emit(
      const DriveJob(
        kind: DriveJobKind.restore,
        phase: DriveJobPhase.done,
        records: 3,
        photos: 2,
        photoTotal: 2,
        missing: 1,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Data dipulihkan'), findsOneWidget);
    expect(find.textContaining('1 file tidak ditemukan'), findsOneWidget);
  });
}

class _Opener extends ConsumerWidget {
  const _Opener();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Job harus ada sebelum sheet dibuka, seperti di kartu Drive.
    return TextButton(
      onPressed: () {
        ref.read(driveJobProvider.notifier);
        (ref.read(driveJobProvider.notifier) as _Job).emit(
          const DriveJob(kind: DriveJobKind.restore),
        );
        showDriveJobSheet(context);
      },
      child: const Text('buka'),
    );
  }
}
