import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../domain/brew_session.dart';

class ManualInputScreen extends ConsumerStatefulWidget {
  const ManualInputScreen({super.key});

  @override
  ConsumerState<ManualInputScreen> createState() => _ManualInputScreenState();
}

class _ManualInputScreenState extends ConsumerState<ManualInputScreen> {
  final _beanCtrl = TextEditingController(text: 'Gayo Pantan Musara');
  final _roasterCtrl = TextEditingController(text: '@LocalRoastery');
  final _originCtrl = TextEditingController(text: 'Gayo');
  final _noteCtrl = TextEditingController(text: 'Floral & Brown Sugar');

  void _save({required bool toStory}) {
    ref.read(brewSessionProvider.notifier).updateBean(
          beanName: _beanCtrl.text.trim(),
          roastery: _roasterCtrl.text.trim(),
          origin: _originCtrl.text.trim(),
          process: 'Natural',
          clicks: 15,
          ratio: '1:15',
          tempC: 91,
        );
    ref.read(brewSessionProvider.notifier).setTasteNote(_noteCtrl.text.trim());
    context.push(toStory ? '/story' : '/dialin');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input Manual Gratis')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: BrewTheme.cardSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: BrewTheme.borderSubtle),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _beanCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Biji Kopi'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _roasterCtrl,
                  decoration: const InputDecoration(labelText: 'Roastery / Cafe'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _originCtrl,
                  decoration: const InputDecoration(labelText: 'Origin / Negara'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(labelText: 'Catatan Rasa'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton(
                    onPressed: () => _save(toStory: true),
                    style: FilledButton.styleFrom(
                      backgroundColor: BrewTheme.accentOrange,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text(
                      'Simpan & Buat Story 9:16 (Gratis)',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => _save(toStory: false),
                    child: const Text('Lanjut ke Dial-in & Timer'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
