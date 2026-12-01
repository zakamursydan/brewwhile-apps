import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../../core/supabase_config.dart';
import '../../brew/domain/brew_session.dart';

class PassportScreen extends ConsumerStatefulWidget {
  const PassportScreen({super.key});

  @override
  ConsumerState<PassportScreen> createState() => _PassportScreenState();
}

class _PassportScreenState extends ConsumerState<PassportScreen> {
  String _idTab = 'nusantara'; // 'nusantara' | 'world'
  String _globalFilter = 'all'; // 'all' | 'africa' | 'latam' | 'asia_pacific' | 'indonesia'
  List<Map<String, dynamic>> _origins = [];

  @override
  void initState() {
    super.initState();
    _loadOrigins();
  }

  Future<void> _loadOrigins() async {
    final client = SupabaseConfig.clientOrNull;
    if (client == null) {
      setState(() {
        _origins = [
          {'origin_name': 'Argopuro', 'min_elevation_masl': 1400, 'filter_group': 'indonesia'},
          {'origin_name': 'Kerinci', 'min_elevation_masl': 1620, 'filter_group': 'indonesia'},
          {'origin_name': 'Yirgacheffe', 'min_elevation_masl': 2100, 'filter_group': 'africa'},
          {'origin_name': 'Huila', 'min_elevation_masl': 1750, 'filter_group': 'latam'},
        ];
      });
      return;
    }
    final rows = await client.from('master_origins').select().limit(50);
    if (mounted) {
      setState(() => _origins = List<Map<String, dynamic>>.from(rows));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(brewSessionProvider);
    final notifier = ref.read(brewSessionProvider.notifier);
    final isEn = s.language == 'en';

    final filtered = _origins.where((o) {
      final grp = o['filter_group'] ?? 'indonesia';
      if (!isEn) {
        return _idTab == 'nusantara' ? grp == 'indonesia' : grp != 'indonesia';
      }
      if (_globalFilter == 'all') return true;
      return grp == _globalFilter;
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PASPOR KOPI', style: BrewTheme.mono(size: 10)),
                  Text(
                    isEn ? 'Origin Passport' : 'Peta Eksplorasi Origin',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: notifier.toggleLanguage,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: BrewTheme.wellSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: BrewTheme.borderSubtle),
                      ),
                      child: Text(
                        s.language.toUpperCase(),
                        style: BrewTheme.mono(size: 10, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: BrewTheme.accentOrange,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${filtered.length} ORIGIN',
                      style: BrewTheme.mono(size: 10, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Dual-mode: ID = 2 Tab, EN Global = Horizontal Filter Chips
          if (!isEn)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: BrewTheme.cardSurface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: BrewTheme.borderSubtle),
              ),
              child: Row(
                children: [
                  _idTabBtn('nusantara', 'Nusantara (34)'),
                  _idTabBtn('world', 'Paspor Dunia (15+)'),
                ],
              ),
            )
          else
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _chip('all', 'All World'),
                  _chip('africa', 'Africa'),
                  _chip('latam', 'LatAm'),
                  _chip('asia_pacific', 'Asia-Pacific'),
                  _chip('indonesia', '✦ Indonesia (34)'),
                ],
              ),
            ),
          const SizedBox(height: 16),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.95,
            ),
            itemCount: filtered.length,
            itemBuilder: (_, i) {
              final item = filtered[i];
              final unit = isEn ? 'MASL' : 'mdpl';
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: BrewTheme.cardSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: BrewTheme.accentOrange.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      (item['origin_name'] as String)
                          .substring(0, 3)
                          .toUpperCase(),
                      style: BrewTheme.mono(
                        size: 13,
                        color: BrewTheme.accentOrange,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item['origin_name'] ?? '',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${item['min_elevation_masl'] ?? 1400} $unit',
                      style: BrewTheme.mono(size: 9),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _idTabBtn(String key, String label) {
    final active = _idTab == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _idTab = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? BrewTheme.accentOrange : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: active ? Colors.black : BrewTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String key, String label) {
    final active = _globalFilter == key;
    return GestureDetector(
      onTap: () => setState(() => _globalFilter = key),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? Colors.white : BrewTheme.cardSurface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: BrewTheme.borderSubtle),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? Colors.black : BrewTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
