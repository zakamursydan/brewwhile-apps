import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/brew_gauges.dart';
import '../domain/brew_session.dart';

class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({super.key});

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  int _seconds = 75;
  bool _running = false;
  Timer? _timer;

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _seconds = 0;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _stageLabel {
    if (_seconds < 45) return 'Bloom · 45g Air';
    if (_seconds < 110) return 'Pour Kedua · 120g Air';
    return 'Final Pour · 225g Air';
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(brewSessionProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => context.push('/dialin'),
                icon: const Icon(LucideIcons.sliders),
              ),
              Column(
                children: [
                  Text(
                    'MODE SEDUH AKTIF',
                    style: BrewTheme.mono(
                      size: 10,
                      color: BrewTheme.accentOrange,
                    ),
                  ),
                  Text(
                    '${s.dripper} · 4:6 Method',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: _reset,
                icon: const Icon(LucideIcons.rotateCcw, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: BrewTheme.cardSurface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: BrewTheme.borderSubtle),
            ),
            child: Column(
              children: [
                CircularTimerGauge(
                  seconds: _seconds,
                  targetSeconds: 180,
                  stageLabel: _stageLabel,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _toggle,
                        style: FilledButton.styleFrom(
                          backgroundColor: BrewTheme.accentOrange,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: Icon(
                          _running ? LucideIcons.pause : LucideIcons.play,
                          size: 16,
                        ),
                        label: Text(
                          _running ? 'Jeda Seduh' : 'Mulai Seduh',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => context.push('/taste'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Selesai →'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
