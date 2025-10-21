import '../models/say_s_models.dart';

class SaySState {
  final ActivityScreen screen;
  final ActivityMode? mode;
  final int currentRound;
  final RoundPhase phase;
  final List<bool> completedRounds;
  final bool showTryButton;
  final String? currentAudio;

  SaySState({
    this.screen = ActivityScreen.opening,
    this.mode,
    this.currentRound = 0,
    this.phase = RoundPhase.watch,
    this.completedRounds = const [false, false, false],
    this.showTryButton = false,
    this.currentAudio,
  });

  SaySState copyWith({
    ActivityScreen? screen,
    ActivityMode? mode,
    int? currentRound,
    RoundPhase? phase,
    List<bool>? completedRounds,
    bool? showTryButton,
    String? currentAudio,
  }) {
    return SaySState(
      screen: screen ?? this.screen,
      mode: mode ?? this.mode,
      currentRound: currentRound ?? this.currentRound,
      phase: phase ?? this.phase,
      completedRounds: completedRounds ?? this.completedRounds,
      showTryButton: showTryButton ?? this.showTryButton,
      currentAudio: currentAudio ?? this.currentAudio,
    );
  }
}
