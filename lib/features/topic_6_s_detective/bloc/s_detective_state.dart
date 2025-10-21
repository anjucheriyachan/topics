part of 's_detective_bloc.dart';

enum GamePhase { opening, playing, hintDialog, celebrating }

class SDetectiveState extends Equatable {
  final GamePhase phase;
  final List<LetterItem> letters;
  final int foundCount;
  final int wrongTapCount;
  final int? hintLetterIndex;
  final bool showFeedback;
  final String feedbackMessage;

  const SDetectiveState({
    this.phase = GamePhase.opening,
    this.letters = const [],
    this.foundCount = 0,
    this.wrongTapCount = 0,
    this.hintLetterIndex,
    this.showFeedback = false,
    this.feedbackMessage = '',
  });

  SDetectiveState copyWith({
    GamePhase? phase,
    List<LetterItem>? letters,
    int? foundCount,
    int? wrongTapCount,
    int? hintLetterIndex,
    bool? showFeedback,
    String? feedbackMessage,
  }) {
    return SDetectiveState(
      phase: phase ?? this.phase,
      letters: letters ?? this.letters,
      foundCount: foundCount ?? this.foundCount,
      wrongTapCount: wrongTapCount ?? this.wrongTapCount,
      hintLetterIndex: hintLetterIndex,
      showFeedback: showFeedback ?? this.showFeedback,
      feedbackMessage: feedbackMessage ?? this.feedbackMessage,
    );
  }

  @override
  List<Object?> get props => [
    phase,
    letters,
    foundCount,
    wrongTapCount,
    hintLetterIndex,
    showFeedback,
    feedbackMessage,
  ];
}
