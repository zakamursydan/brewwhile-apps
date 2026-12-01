import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../domain/brew_session.dart';

class DialinScreen extends ConsumerWidget {
  const DialinScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(brewSessionProvider);
    final notifier = ref.read(brewSessionProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Dial-in Resep'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: BrewTheme.wellSurface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: BrewTheme.accentOrange.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              'Kuota AI: ${s.aiQuotaRemaining}/5',
              style: BrewTheme.mono(size: 10, color: BrewTheme.accentOrange),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: BrewTheme.cardSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: BrewTheme.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.beanName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${s.roastery} · ${s.grinder}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: BrewTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _box('GRINDER', '${s.grinderClicks} Klik', highlight: true),
                      _box('RASIO', s.ratio),
                      _box('SUHU AIR', '${s.waterTempC}°C'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () => notifier.stepGrinderClick(-1),
                        child: const Text('-1 Klik'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () => notifier.stepGrinderClick(1),
                        child: const Text('+1 Klik'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () => context.go('/timer'),
                style: FilledButton.styleFrom(
                  backgroundColor: BrewTheme.accentOrange,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Mulai Circular Timer →',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(String label, String val, {bool highlight = false}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: BrewTheme.wellSurface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(label, style: BrewTheme.mono(size: 9)),
            const SizedBox(height: 4),
            Text(
              val,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: highlight ? BrewTheme.accentOrange : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
