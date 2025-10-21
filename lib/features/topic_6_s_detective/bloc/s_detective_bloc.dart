import 'dart:async';
import 'dart:math';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';

import '../models/letter_item.dart';
import '../models/data.dart';

part 's_detective_event.dart';
part 's_detective_state.dart';

class SDetectiveBloc extends Bloc<SDetectiveEvent, SDetectiveState> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _effectPlayer =
      AudioPlayer(); // Separate player for effects
  final SDetectiveChapterData chapterData;

  Timer? _inactivityTimer;

  // Wrong tap thresholds for showing feedback
  static const int firstFeedbackThreshold = 3;
  static const int secondFeedbackThreshold = 6;
  static const int hintThreshold = 9;

  // Success audio files mapping to feedback messages
  static const Map<String, String> _successAudioMap = {
    "Yes!": "success/success_1.mp3",
    "Great!": "success/success_2.mp3",
    "Nice!": "success/success_3.mp3",
    "Good!": "success/success_4.mp3",
    "One more!": "success/success_5.mp3",
    "Perfect!": "success/success_6.mp3",
  };

  static const List<String> _failAudios = [
    "fail/fail_1.mp3",
    "fail/fail_2.mp3",
    "fail/fail_3.mp3",
  ];

  SDetectiveBloc({required this.chapterData}) : super(const SDetectiveState()) {
    on<StartGameEvent>(_onStartGame);
    on<LetterTappedEvent>(_onLetterTapped);
    on<ShowHintDialogEvent>(_onShowHintDialog);
    on<ShowHintLetterEvent>(_onShowHintLetter);
    on<DismissHintEvent>(_onDismissHint);
    on<HideFeedbackEvent>(_onHideFeedback);
    on<ResetGameEvent>(_onResetGame);
  }

  void _startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(seconds: 60), () {
      // Show hint dialog after 60 seconds of inactivity
      if (!isClosed) {
        add(ShowHintDialogEvent());
      }
    });
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _startInactivityTimer();
  }

  void _cancelInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
  }

  Future<void> _onStartGame(
    StartGameEvent event,
    Emitter<SDetectiveState> emit,
  ) async {
    final letters = _generateLetters();
    emit(
      state.copyWith(
        phase: GamePhase.playing,
        letters: letters,
        foundCount: 0,
        wrongTapCount: 0,
        hintLetterIndex: null,
      ),
    );

    // Start inactivity timer when game begins
    _startInactivityTimer();
  }

  List<LetterItem> _generateLetters() {
    final random = Random();
    final letters = <LetterItem>[];

    // Get target letter (should be "s")
    final targetLetter = chapterData.targetLetter.toLowerCase();

    // Create 3 capital S and 3 lowercase s
    final targetLetters = <String>[
      targetLetter.toUpperCase(), // S
      targetLetter.toUpperCase(), // S
      targetLetter.toUpperCase(), // S
      targetLetter.toLowerCase(), // s
      targetLetter.toLowerCase(), // s
      targetLetter.toLowerCase(), // s
    ];

    // Get distractor letters from expectedWords[0]
    final distractorLetters = (chapterData.expectedWords[0] as List<dynamic>)
        .map((e) => e.toString())
        .toList();

    // Combine all letters
    final allLetters = [...targetLetters, ...distractorLetters];

    // Shuffle to randomize positions
    allLetters.shuffle(random);

    // Create 4x3 grid (12 letters total)
    int index = 0;
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 3; col++) {
        if (index < allLetters.length) {
          final letter = allLetters[index];
          final isTarget = letter.toLowerCase() == targetLetter;

          letters.add(
            LetterItem(
              letter: letter,
              row: row,
              col: col,
              isTargetLetter: isTarget,
              isFound: false,
            ),
          );
          index++;
        }
      }
    }

    return letters;
  }

  Future<void> _onLetterTapped(
    LetterTappedEvent event,
    Emitter<SDetectiveState> emit,
  ) async {
    // Reset inactivity timer on any user interaction
    _resetInactivityTimer();

    final tappedIndex = state.letters.indexWhere(
      (letter) => letter.row == event.row && letter.col == event.col,
    );

    if (tappedIndex == -1) return;

    final tappedLetter = state.letters[tappedIndex];
    if (tappedLetter.isFound) return;

    if (tappedLetter.isTargetLetter) {
      // Correct tap
      final updatedLetters = List<LetterItem>.from(state.letters);
      updatedLetters[tappedIndex] = tappedLetter.copyWith(isFound: true);

      final newFoundCount = state.foundCount + 1;
      final feedbackMessage = _getFeedbackMessage(newFoundCount);

      // Play sequential audio sequence for correct answer
      _playCorrectAnswerAudioSequence(newFoundCount);

      emit(
        state.copyWith(
          letters: updatedLetters,
          foundCount: newFoundCount,
          wrongTapCount: 0, // Reset wrong tap count on correct tap
          hintLetterIndex: null, // Clear hint
          showFeedback: true,
          feedbackMessage: feedbackMessage,
        ),
      );

      // Auto-hide feedback after audio sequence completes
      await Future.delayed(
        const Duration(milliseconds: 3000),
      ); // Total time for audio sequence
      emit(state.copyWith(showFeedback: false, feedbackMessage: ''));

      // Check if all letters are found
      if (newFoundCount == chapterData.targetLetterCount) {
        // Cancel inactivity timer when all letters are found
        _cancelInactivityTimer();
        await Future.delayed(const Duration(milliseconds: 500));
        emit(state.copyWith(phase: GamePhase.celebrating));
      }
    } else {
      // Wrong tap - oops sound is now played immediately by letter tile widget
      final newWrongTapCount = state.wrongTapCount + 1;

      emit(state.copyWith(wrongTapCount: newWrongTapCount));

      // Check if we need to show feedback or hint dialog
      if (newWrongTapCount == firstFeedbackThreshold) {
        // After 3 wrong taps: "Look for S!" - Duration: 1 sec
        // Wait for oops to finish, then play fail audio
        Future.delayed(const Duration(milliseconds: 500), () {
          _playAudio(_failAudios[0]); // "fail/fail_1.mp3"
        });

        emit(
          state.copyWith(showFeedback: true, feedbackMessage: 'Look for S!'),
        );

        // Auto-hide feedback after 1 second
        await Future.delayed(const Duration(seconds: 1));
        emit(state.copyWith(showFeedback: false, feedbackMessage: ''));
      } else if (newWrongTapCount == secondFeedbackThreshold) {
        // After 6 wrong taps: "Find the curvy S!" - Duration: 1.5 sec
        // Wait for oops to finish, then play fail audio
        Future.delayed(const Duration(milliseconds: 500), () {
          _playAudio(_failAudios[1]); // "fail/fail_2.mp3"
        });

        emit(
          state.copyWith(
            showFeedback: true,
            feedbackMessage: 'Find the curvy S!',
          ),
        );

        // Auto-hide feedback after 1.5 seconds
        await Future.delayed(const Duration(milliseconds: 1500));
        emit(state.copyWith(showFeedback: false, feedbackMessage: ''));
      } else if (newWrongTapCount >= hintThreshold) {
        // After 9 wrong taps and beyond: Show hint dialog for all subsequent wrong taps
        emit(state.copyWith(phase: GamePhase.hintDialog));
      }
    }
  }

  Future<void> _onShowHintDialog(
    ShowHintDialogEvent event,
    Emitter<SDetectiveState> emit,
  ) async {
    emit(state.copyWith(phase: GamePhase.hintDialog));
  }

  Future<void> _onShowHintLetter(
    ShowHintLetterEvent event,
    Emitter<SDetectiveState> emit,
  ) async {
    // Find first unfound target letter
    final hintIndex = state.letters.indexWhere(
      (letter) => letter.isTargetLetter && !letter.isFound,
    );

    if (hintIndex != -1) {
      // Play hint audio - "look_here.mp3"
      _playAudio(_failAudios[2]);

      emit(
        state.copyWith(
          phase: GamePhase.playing,
          hintLetterIndex: hintIndex,
          // Don't reset wrong tap count - keep it so hint dialog shows again on next wrong tap
        ),
      );
    } else {
      emit(state.copyWith(phase: GamePhase.playing));
    }
  }

  Future<void> _onDismissHint(
    DismissHintEvent event,
    Emitter<SDetectiveState> emit,
  ) async {
    emit(
      state.copyWith(
        phase: GamePhase.playing,
        // Don't reset wrong tap count - keep it so hint dialog shows again on next wrong tap
      ),
    );
  }

  Future<void> _onHideFeedback(
    HideFeedbackEvent event,
    Emitter<SDetectiveState> emit,
  ) async {
    emit(state.copyWith(showFeedback: false, feedbackMessage: ''));
  }

  Future<void> _onResetGame(
    ResetGameEvent event,
    Emitter<SDetectiveState> emit,
  ) async {
    // Cancel inactivity timer when game resets
    _cancelInactivityTimer();

    // Reset directly to opening screen
    emit(const SDetectiveState(phase: GamePhase.opening));
  }

  Future<void> _playAudio(String audioFile) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('sounds/$audioFile'));
    } catch (e) {
      print('Error playing audio: $e');
    }
  }

  Future<void> _playEffectAudio(String audioFile) async {
    try {
      await _effectPlayer.stop();
      await _effectPlayer.play(AssetSource('sounds/$audioFile'));
    } catch (e) {
      print('Error playing effect audio: $e');
    }
  }

  Future<void> _playCorrectAnswerAudioSequence(int foundCount) async {
    // Step 1: Play appropriate success audio based on feedback
    String feedbackMessage = _getFeedbackMessage(foundCount);
    String? successAudioFile = _successAudioMap[feedbackMessage];

    if (successAudioFile != null) {
      await _playAudio(successAudioFile);

      // Wait for success audio to finish (estimate ~1000ms)
      await Future.delayed(const Duration(milliseconds: 1200));
    }

    // Step 2: Play star_fill_ding.wav
    await _playEffectAudio('star_fill_ding.wav');
  }

  String _getFeedbackMessage(int foundCount) {
    switch (foundCount) {
      case 1:
        return "Yes!";
      case 2:
        return "Great!";
      case 3:
        return "Nice!";
      case 4:
        return "Good!";
      case 5:
        return "One more!";
      case 6:
        return "Perfect!";
      default:
        return "Yes!";
    }
  }

  @override
  Future<void> close() {
    _cancelInactivityTimer();
    _audioPlayer.dispose();
    _effectPlayer.dispose();
    return super.close();
  }
}
