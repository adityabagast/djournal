import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/controls.dart';
import '../../data/voice_recorder_service.dart';
import '../../../../core/tokens.dart';

enum VoiceRecordMode { voiceOnly, textOnly }

class VoiceRecordSheet extends StatefulWidget {
  const VoiceRecordSheet({
    super.key,
    this.initialMode = VoiceRecordMode.voiceOnly,
  });

  final VoiceRecordMode initialMode;

  static Future<VoiceRecordingResult?> show(
    BuildContext context, {
    VoiceRecordMode initialMode = VoiceRecordMode.voiceOnly,
  }) {
    return showModalBottomSheet<VoiceRecordingResult>(
      context: context,
      sheetAnimationStyle: appSheetAnimation,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VoiceRecordSheet(initialMode: initialMode),
    );
  }

  @override
  State<VoiceRecordSheet> createState() => _VoiceRecordSheetState();
}

class _VoiceRecordSheetState extends State<VoiceRecordSheet>
    with SingleTickerProviderStateMixin {
  late final VoiceRecorderService _recorder;
  late VoiceRecordMode _mode;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  bool _starting = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _recorder = VoiceRecorderService();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _recorder.addListener(_onRecorderUpdate);
    _startRecording();
  }

  void _onRecorderUpdate() {
    if (mounted) setState(() {});
  }

  Future<void> _startRecording() async {
    setState(() {
      _starting = true;
      _errorMessage = null;
    });

    final success = await _recorder.startRecording(
      recordAudio: _mode == VoiceRecordMode.voiceOnly,
      enableSpeech: _mode == VoiceRecordMode.textOnly,
    );
    if (!mounted) return;

    if (!success) {
      setState(() {
        _starting = false;
        _errorMessage = context.l10n.voiceMicError;
      });
    } else {
      setState(() => _starting = false);
    }
  }

  Future<void> _switchMode(VoiceRecordMode next) async {
    if (_mode == next) return;
    await _recorder.cancelRecording();
    setState(() => _mode = next);
    await _startRecording();
  }

  @override
  void dispose() {
    _recorder.removeListener(_onRecorderUpdate);
    _pulseController.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {
    await _recorder.cancelRecording();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _finish() async {
    final result = await _recorder.stopRecording();
    if (!mounted) return;

    if (result != null) {
      final finalResult = _mode == VoiceRecordMode.textOnly
          ? VoiceRecordingResult(
              audioPath: '',
              durationMs: result.durationMs,
              transcript: result.transcript,
            )
          : VoiceRecordingResult(
              audioPath: result.audioPath,
              durationMs: result.durationMs,
              transcript: '',
            );

      Navigator.of(context).pop(finalResult);
    } else {
      Navigator.of(context).pop();
    }
  }

  String _formatTimer(int milliseconds) {
    final seconds = (milliseconds / 1000).floor();
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final c = context.colors;
    final audio = _mode == VoiceRecordMode.voiceOnly;
    final paused = _recorder.isPaused;
    final status = _starting
        ? l.voicePreparing
        : !audio
        ? l.voiceTapFinish
        : paused
        ? l.voiceTapResume
        : l.voiceTapPause;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        boxShadow: bottomPanelShadow(c),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.sm,
        AppSpace.xl,
        AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(),
              const SizedBox(height: AppSpace.md),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          audio ? l.voiceNote : l.voiceDictateTitle,
                          style: t.titleMedium?.copyWith(
                            fontSize: AppFontSize.heading,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          audio ? l.voiceAudioSub : l.voiceDictateSub,
                          style: TextStyle(
                            fontSize: AppFontSize.meta,
                            color: c.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RoundButton(
                    icon: Icons.close_rounded,
                    tooltip: l.cancel,
                    onPressed: _cancel,
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              PillSegments<VoiceRecordMode>(
                values: VoiceRecordMode.values,
                labels: [l.voiceModeAudio, l.voiceModeDictate],
                selected: _mode,
                onChanged: _switchMode,
              ),
              const SizedBox(height: AppSpace.lg),
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  decoration: BoxDecoration(
                    color: c.dangerSoft,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: c.onDangerSoft,
                        size: 22,
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: t.bodySmall?.copyWith(color: c.onDangerSoft),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                ExcludeSemantics(
                  child: _Wave(
                    level: paused ? 0 : _recorder.currentAmplitude,
                    color: c.primary,
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                Text(
                  _formatTimer(_recorder.elapsedMilliseconds),
                  textAlign: TextAlign.center,
                  style: t.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                Center(
                  child: Semantics(
                    button: true,
                    label: audio
                        ? (paused ? l.voiceResume : l.voicePause)
                        : l.voiceFinish,
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: _starting
                          ? null
                          : audio
                          ? _recorder.togglePause
                          : _finish,
                      child: AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) => Container(
                          width: 92,
                          height: 92,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.dangerSoft,
                            border: Border.all(
                              color: c.expense.withValues(
                                alpha: paused
                                    ? 0
                                    : (_pulseAnimation.value - 0.9) * 0.8,
                              ),
                              width: 4,
                            ),
                          ),
                          child: child,
                        ),
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: c.expense,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            !audio
                                ? Icons.stop_rounded
                                : paused
                                ? Icons.mic_rounded
                                : Icons.pause_rounded,
                            color: c.surface,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    status,
                    textAlign: TextAlign.center,
                    style: t.bodySmall?.copyWith(color: c.muted),
                  ),
                ),
                if (!audio) ...[
                  const SizedBox(height: AppSpace.lg),
                  Container(
                    constraints: const BoxConstraints(
                      minHeight: 76,
                      maxHeight: 140,
                    ),
                    decoration: BoxDecoration(
                      color: c.subtle,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    padding: const EdgeInsets.all(AppSpace.md),
                    child: SingleChildScrollView(
                      reverse: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.voiceTranscriptLabel,
                            style: TextStyle(
                              fontSize: AppFontSize.caption,
                              fontWeight: FontWeight.w600,
                              color: c.muted,
                            ),
                          ),
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            _recorder.liveTranscript.isEmpty
                                ? l.voiceTranscriptEmpty
                                : _recorder.liveTranscript,
                            style: TextStyle(
                              color: _recorder.liveTranscript.isEmpty
                                  ? c.muted
                                  : c.ink,
                              fontSize: AppFontSize.body,
                              fontWeight: FontWeight.w500,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: AppSpace.lg),
              FilledButton(
                onPressed: _starting || _errorMessage != null ? null : _finish,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: const StadiumBorder(),
                ),
                child: Text(l.voiceContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gelombang suara: batang-batang tipis selebar sheet, tinggi mengikuti
/// kerasnya suara.
class _Wave extends StatelessWidget {
  const _Wave({required this.level, required this.color});

  final double level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const pattern = [0.35, 0.6, 0.45, 0.9, 0.55, 0.75, 0.4, 1.0, 0.5, 0.7];
    return SizedBox(
      height: 48,
      child: LayoutBuilder(
        builder: (context, box) {
          final count = (box.maxWidth / 10).floor().clamp(8, 48);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < count; i++)
                AnimatedContainer(
                  duration: AppMotion.instant,
                  width: 4,
                  height: (8 + 40 * level * pattern[i % pattern.length]).clamp(
                    8.0,
                    48.0,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
