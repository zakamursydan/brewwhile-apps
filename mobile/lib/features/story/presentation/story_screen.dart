import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../app/theme.dart';
import '../../brew/domain/brew_session.dart';

class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key});

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen> {
  final _cardKey = GlobalKey();
  int _tpl = 0; // 0: Cinematic, 1: Dashboard, 2: Editorial
  bool _exporting = false;

  Future<void> _exportAndShare() async {
    setState(() => _exporting = true);
    try {
      final boundary =
          _cardKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/brewwhile_story.png');
      await file.writeAsBytes(byteData!.buffer.asUint8List());
      await Share.shareXFiles([XFile(file.path)], text: 'BrewWhile Story');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(brewSessionProvider);
    final titles = ['1. Cinematic', '2. Dashboard', '3. Editorial'];

    return Scaffold(
      appBar: AppBar(title: const Text('IG Story 9:16 (Gratis)')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final active = _tpl == i;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(titles[i]),
                    selected: active,
                    onSelected: (_) => setState(() => _tpl = i),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: RepaintBoundary(
                    key: _cardKey,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: _tpl == 2
                            ? const Color(0xFFFAF6F0)
                            : BrewTheme.cardSurface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: BrewTheme.accentOrange.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'BREWING WHILE · ${s.moment.toUpperCase()}',
                            style: BrewTheme.mono(
                              size: 10,
                              color: BrewTheme.accentOrange,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.beanName,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: _tpl == 2
                                      ? const Color(0xFF1F1A17)
                                      : Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${s.roastery} · ${s.origin}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _tpl == 2
                                      ? Colors.black54
                                      : BrewTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${s.dripper} · ${s.grinderClicks} Klik · ${s.ratio} · ${s.waterTempC}°C',
                                style: BrewTheme.mono(
                                  size: 11,
                                  color: BrewTheme.accentOrange,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Taste: ${s.tasteNote}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _tpl == 2
                                  ? const Color(0xFF1F1A17)
                                  : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _exporting ? null : _exportAndShare,
                style: FilledButton.styleFrom(
                  backgroundColor: BrewTheme.accentOrange,
                  foregroundColor: Colors.black,
                ),
                child: Text(
                  _exporting ? 'Mengekspor PNG...' : 'Bagikan Story 9:16',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
