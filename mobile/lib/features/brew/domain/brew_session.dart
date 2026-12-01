import 'package:flutter_riverpod/flutter_riverpod.dart';

class BrewSession {
  final String beanName;
  final String roastery;
  final String origin;
  final String process;
  final int elevationMasl;
  final int stockGrams;
  final String grinder;
  final int grinderClicks;
  final String dripper;
  final String ratio;
  final int waterTempC;
  final String moment;
  final String tasteNote;
  final int aiQuotaRemaining;
  final bool hasBeans;
  final String language; // 'id' | 'en'

  const BrewSession({
    this.beanName = 'Argopuro Walida',
    this.roastery = '@SpaceRoasters',
    this.origin = 'Argopuro',
    this.process = 'Anaerobic Natural',
    this.elevationMasl = 1400,
    this.stockGrams = 25,
    this.grinder = 'Timemore C2',
    this.grinderClicks = 14,
    this.dripper = 'V60',
    this.ratio = '1:15',
    this.waterTempC = 90,
    this.moment = 'Ngoding pagi',
    this.tasteNote = 'Peach Manis',
    this.aiQuotaRemaining = 5,
    this.hasBeans = true,
    this.language = 'id',
  });

  BrewSession copyWith({
    String? beanName,
    String? roastery,
    String? origin,
    String? process,
    int? elevationMasl,
    int? stockGrams,
    String? grinder,
    int? grinderClicks,
    String? dripper,
    String? ratio,
    int? waterTempC,
    String? moment,
    String? tasteNote,
    int? aiQuotaRemaining,
    bool? hasBeans,
    String? language,
  }) {
    return BrewSession(
      beanName: beanName ?? this.beanName,
      roastery: roastery ?? this.roastery,
      origin: origin ?? this.origin,
      process: process ?? this.process,
      elevationMasl: elevationMasl ?? this.elevationMasl,
      stockGrams: stockGrams ?? this.stockGrams,
      grinder: grinder ?? this.grinder,
      grinderClicks: grinderClicks ?? this.grinderClicks,
      dripper: dripper ?? this.dripper,
      ratio: ratio ?? this.ratio,
      waterTempC: waterTempC ?? this.waterTempC,
      moment: moment ?? this.moment,
      tasteNote: tasteNote ?? this.tasteNote,
      aiQuotaRemaining: aiQuotaRemaining ?? this.aiQuotaRemaining,
      hasBeans: hasBeans ?? this.hasBeans,
      language: language ?? this.language,
    );
  }
}

class BrewSessionNotifier extends StateNotifier<BrewSession> {
  BrewSessionNotifier() : super(const BrewSession());

  void setMoment(String m) => state = state.copyWith(moment: m);

  void stepGrinderClick(int delta) {
    final next = (state.grinderClicks + delta).clamp(6, 36);
    state = state.copyWith(grinderClicks: next);
  }

  void toggleEmptyState() => state = state.copyWith(hasBeans: !state.hasBeans);

  void toggleLanguage() =>
      state = state.copyWith(language: state.language == 'id' ? 'en' : 'id');

  void updateBean({
    required String beanName,
    required String roastery,
    required String origin,
    required String process,
    required int clicks,
    required String ratio,
    required int tempC,
  }) {
    state = state.copyWith(
      beanName: beanName,
      roastery: roastery,
      origin: origin,
      process: process,
      grinderClicks: clicks,
      ratio: ratio,
      waterTempC: tempC,
      hasBeans: true,
    );
  }

  void setTasteNote(String note) => state = state.copyWith(tasteNote: note);

  void consumeAiQuota() {
    if (state.aiQuotaRemaining > 0) {
      state = state.copyWith(aiQuotaRemaining: state.aiQuotaRemaining - 1);
    }
  }
}

final brewSessionProvider =
    StateNotifierProvider<BrewSessionNotifier, BrewSession>(
  (ref) => BrewSessionNotifier(),
);
