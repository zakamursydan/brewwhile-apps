import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../app/theme.dart';
import '../../../core/supabase_config.dart';
import '../domain/brew_session.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _scanning = false;

  Future<void> _pickAndAnalyze(ImageSource source) async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: source, imageQuality: 75);
    if (xfile == null) return;

    setState(() => _scanning = true);
    try {
      final client = SupabaseConfig.clientOrNull;
      if (client == null) {
        if (mounted) context.push('/dialin');
        return;
      }

      final bytes = await xfile.readAsBytes();
      final res = await client.functions.invoke(
        'ai-dial-in',
        body: {'imageBase64': base64Encode(bytes)},
      );

      final body = res.data as Map<String, dynamic>? ?? {};
      if (body['status'] == 'fallback_manual') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                body['message'] ?? 'Label kurang jelas, silakan lengkapi manual',
              ),
            ),
          );
          context.push('/manual');
        }
        return;
      }

      final data = body['data'] as Map<String, dynamic>?;
      if (data != null && mounted) {
        final notifier = ProviderScope.containerOf(context)
            .read(brewSessionProvider.notifier);
        notifier.updateBean(
          beanName: data['bean_name'] ?? 'Custom Origin',
          roastery: data['roastery'] ?? 'Local Roaster',
          origin: data['origin'] ?? 'Indonesia',
          process: data['process'] ?? 'Washed',
          clicks: (data['recommended_clicks'] as num?)?.toInt() ?? 14,
          ratio: data['ratio'] ?? '1:15',
          tempC: (data['water_temp_c'] as num?)?.toInt() ?? 90,
        );
        if (body['quota_deducted'] == true) {
          notifier.consumeAiQuota();
        }
        context.push('/dialin');
      }
    } catch (_) {
      if (mounted) context.push('/manual');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Kemasan Kopi')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: BrewTheme.cardSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: BrewTheme.borderSubtle),
              ),
              child: Column(
                children: [
                  const Icon(
                    LucideIcons.scanLine,
                    size: 48,
                    color: BrewTheme.accentOrange,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Foto Label Bungkus Kopi',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'AI membaca origin, proses, dan memberi rekomendasi klik grinder. Jika foto buram, kuota gratis 5/5 tidak dipotong.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: BrewTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: _scanning
                          ? null
                          : () => _pickAndAnalyze(ImageSource.camera),
                      style: FilledButton.styleFrom(
                        backgroundColor: BrewTheme.accentOrange,
                        foregroundColor: Colors.black,
                      ),
                      icon: const Icon(LucideIcons.camera, size: 18),
                      label: Text(
                        _scanning ? 'Menganalisis...' : 'Ambil Foto (AI Dial-in)',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      onPressed: _scanning
                          ? null
                          : () => _pickAndAnalyze(ImageSource.gallery),
                      child: const Text('Pilih dari Galeri'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: () => context.push('/manual'),
              child: const Text(
                'Atau Foto & Tulis Manual Gratis (Langsung Story 9:16) →',
                style: TextStyle(color: BrewTheme.accentOrange),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
