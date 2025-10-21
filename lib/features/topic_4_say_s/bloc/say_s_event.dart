import '../models/say_s_models.dart';

abstract class SaySEvent {}

class StartActivity extends SaySEvent {
  final ActivityMode mode;
  StartActivity(this.mode);
}

class StartRound extends SaySEvent {
  final int roundNumber;
  StartRound(this.roundNumber);
}

class PhaseChanged extends SaySEvent {
  final RoundPhase phase;
  PhaseChanged(this.phase);
}

class TryButtonAppeared extends SaySEvent {}

class TryCompleted extends SaySEvent {}

class PlayWatchAudio extends SaySEvent {}

class ContinueToNextRound extends SaySEvent {}

class RoundCompleted extends SaySEvent {}

class ShowAchievement extends SaySEvent {}

class ShowTransition extends SaySEvent {}

class AutoAdvanceTriggered extends SaySEvent {}
