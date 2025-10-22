import 'word_model.dart';

enum StarType { empty, gold, green, blue, red }

enum GamePhase {
  parentTip,
  listenMode,
  opening,
  wordReady,
  recording,
  soundDetected,
  noSound,
  processing,
  result,
  achievement,
  summary,
  transition,
}

enum RecognitionQuality { none, gold, green, blue }

class SpeechPracticeState {
  final GamePhase phase;
  final int currentWordIndex;
  final List<StarType> stars;
  final bool isRecording;
  final bool hasSoundDetected;
  final String? feedbackText;
  final List<WordModel> words;
  final RecognitionQuality recognitionQuality;
  final int attemptCount;
  final bool isSoundDetectedWhileRecording;
  final bool isListenOnlyMode;

  SpeechPracticeState({
    required this.phase,
    required this.currentWordIndex,
    required this.stars,
    required this.isRecording,
    required this.hasSoundDetected,
    this.feedbackText,
    required this.words,
    this.recognitionQuality = RecognitionQuality.none,
    this.attemptCount = 0,
    this.isSoundDetectedWhileRecording = false,
    this.isListenOnlyMode = false,
  });

  WordModel get currentWord {
    // Safety check to prevent index out of bounds
    if (currentWordIndex >= words.length) {
      return words.last;
    }
    return words[currentWordIndex];
  }

  int get starsEarned => stars.where((s) => s != StarType.empty).length;
  bool get allWordsComplete => currentWordIndex >= words.length;

  SpeechPracticeState copyWith({
    GamePhase? phase,
    int? currentWordIndex,
    List<StarType>? stars,
    bool? isRecording,
    bool? hasSoundDetected,
    String? feedbackText,
    List<WordModel>? words,
    RecognitionQuality? recognitionQuality,
    int? attemptCount,
    bool? isSoundDetectedWhileRecording,
    bool? isListenOnlyMode,
  }) {
    return SpeechPracticeState(
      phase: phase ?? this.phase,
      currentWordIndex: currentWordIndex ?? this.currentWordIndex,
      stars: stars ?? this.stars,
      isRecording: isRecording ?? this.isRecording,
      hasSoundDetected: hasSoundDetected ?? this.hasSoundDetected,
      feedbackText: feedbackText,
      words: words ?? this.words,
      recognitionQuality: recognitionQuality ?? this.recognitionQuality,
      attemptCount: attemptCount ?? this.attemptCount,
      isSoundDetectedWhileRecording:
          isSoundDetectedWhileRecording ?? this.isSoundDetectedWhileRecording,
      isListenOnlyMode: isListenOnlyMode ?? this.isListenOnlyMode,
    );
  }

  factory SpeechPracticeState.initial() {
    final words = [
      const WordModel(word: 'Sun', emoji: '☀️'),
      const WordModel(word: 'Snake', emoji: '🐍'),
      const WordModel(word: 'Sand', emoji: '🏖️'),
    ];

    return SpeechPracticeState(
      phase: GamePhase.parentTip,
      currentWordIndex: 0,
      stars: List.filled(words.length, StarType.empty),
      isRecording: false,
      hasSoundDetected: false,
      words: words,
      recognitionQuality: RecognitionQuality.none,
      attemptCount: 0,
      isSoundDetectedWhileRecording: false,
    );
  }
}
