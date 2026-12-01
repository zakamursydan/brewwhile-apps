import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../domain/brew_session.dart';

class TasteScreen extends ConsumerWidget {
  const TasteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(brewSessionProvider);
    final notifier = ref.read(brewSessionProvider.notifier);
    final options = [
      ('Terlalu Asam', 'Turunkan -1 klik grinder atau naikkan suhu +1°C'),
      ('Sweet Spot · Peach Manis', 'Ekstraksi seimbang! Simpan resep ini.'),
      ('Terlalu Pahit', 'Naikkan +1 klik grinder atau kurangi waktu seduh'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Kalibrasi Rasa (3-Tap)')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bagaimana rasa seduhanmu barusan?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            ...options.map((opt) {
              final active = s.tasteNote == opt.$1;
              return GestureDetector(
                onTap: () => notifier.setTasteNote(opt.$1),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: BrewTheme.cardSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: active
                          ? BrewTheme.accentOrange
                          : BrewTheme.borderSubtle,
                      width: active ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        opt.$1,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: active ? BrewTheme.accentOrange : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        opt.$2,
                        style: const TextStyle(
                          fontSize: 12,
                          color: BrewTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () => context.push('/story'),
                style: FilledButton.styleFrom(
                  backgroundColor: BrewTheme.accentOrange,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Buat IG Story 9:16 (Gratis 100%) →',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
