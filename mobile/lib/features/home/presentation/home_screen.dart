import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/brew_gauges.dart';
import '../../brew/domain/brew_session.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(brewSessionProvider);
    final notifier = ref.read(brewSessionProvider.notifier);
    final moments = ['Ngoding pagi', 'Hujan sore', 'Baca buku'];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
        children: [
          // Header: Logo Putih berlatar #FF9500 + Greeting + Notifikasi SAJA (tanpa avatar profil)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: BrewTheme.accentOrange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset(
                      'assets/brand/brewwhile-logo-white.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Text(
                          'B',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat pagi,',
                        style: TextStyle(
                          fontSize: 11,
                          color: BrewTheme.textSecondary,
                        ),
                      ),
                      Text(
                        'Dimas Suryo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: notifier.toggleEmptyState,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: BrewTheme.wellSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: BrewTheme.borderSubtle),
                      ),
                      child: Text(
                        session.hasBeans ? '0 Biji' : 'Ada Biji',
                        style: BrewTheme.mono(size: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Stok Argopuro tersisa 25g (1x seduh)'),
                        ),
                      );
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: BrewTheme.wellSurface,
                      side: const BorderSide(color: BrewTheme.borderSubtle),
                    ),
                    icon: const Icon(LucideIcons.bell, size: 18),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Brewing While Pills
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: moments.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final m = moments[i];
                final active = session.moment == m;
                return GestureDetector(
                  onTap: () => notifier.setMoment(m),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? Colors.white : BrewTheme.wellSurface,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      m,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? Colors.black : BrewTheme.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Empty State User Baru (0 Biji) vs Focal Bean Card
          if (!session.hasBeans)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: BrewTheme.cardSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: BrewTheme.accentOrange.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    LucideIcons.plusCircle,
                    color: BrewTheme.accentOrange,
                    size: 36,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Tambah Biji Pertamamu',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Scan bungkus kopi untuk AI Dial-in atau catat seduhan manual pertamamu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: BrewTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => context.push('/scan'),
                          style: FilledButton.styleFrom(
                            backgroundColor: BrewTheme.accentOrange,
                            foregroundColor: Colors.black,
                          ),
                          child: const Text('Scan Kopi'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push('/manual'),
                          child: const Text('Input Manual'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: BrewTheme.cardSurface,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: BrewTheme.borderSubtle),
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${session.origin.toUpperCase()} · ${session.process.toUpperCase()}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: BrewTheme.accentOrange,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              session.beanName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${session.roastery} · ${session.elevationMasl} mdpl',
                              style: const TextStyle(
                                fontSize: 12,
                                color: BrewTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      RadialStockRing(grams: session.stockGrams),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: const BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(color: BrewTheme.borderSubtle),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _metric('Status', 'Peak D-12'),
                        _metric(
                          'Target',
                          '${session.waterTempC}°C · ${session.ratio}',
                        ),
                        _metric('Dripper', session.dripper),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton(
                      onPressed: () => context.push('/dialin'),
                      style: FilledButton.styleFrom(
                        backgroundColor: BrewTheme.accentOrange,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Mulai Seduh Sekarang',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Icon(LucideIcons.arrowRight, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),

          // Precision Grinder Dial (#B1)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: BrewTheme.cardSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: BrewTheme.borderSubtle),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.grinder,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Sweet spot AI · 68% akurasi',
                      style: TextStyle(
                        fontSize: 11,
                        color: BrewTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    _stepBtn('-', () => notifier.stepGrinderClick(-1)),
                    SizedBox(
                      width: 38,
                      child: Center(
                        child: Text(
                          '${session.grinderClicks}',
                          style: BrewTheme.mono(
                            size: 20,
                            color: BrewTheme.accentOrange,
                          ),
                        ),
                      ),
                    ),
                    _stepBtn('+', () => notifier.stepGrinderClick(1)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: BrewTheme.textSecondary),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _stepBtn(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: BrewTheme.wellSurface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
