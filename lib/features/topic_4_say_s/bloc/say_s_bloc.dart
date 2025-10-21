import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'say_s_event.dart';
import 'say_s_state.dart';
import '../models/say_s_models.dart';

class SaySBloc extends Bloc<SaySEvent, SaySState> {
  Timer? _timer;
  final AudioPlayer _audioPlayer = AudioPlayer();

  SaySBloc() : super(SaySState()) {
    on<StartActivity>(_onStartActivity);
    on<StartRound>(_onStartRound);
    on<PhaseChanged>(_onPhaseChanged);
    on<TryButtonAppeared>(_onTryButtonAppeared);
    on<TryCompleted>(_onTryCompleted);
    on<PlayWatchAudio>(_onPlayWatchAudio);
    on<ContinueToNextRound>(_onContinueToNextRound);
    on<RoundCompleted>(_onRoundCompleted);
    on<ShowAchievement>(_onShowAchievement);
    on<ShowTransition>(_onShowTransition);
    on<AutoAdvanceTriggered>(_onAutoAdvanceTriggered);
  }

  // Start Activity (Practice or Watch)
  void _onStartActivity(StartActivity event, Emitter<SaySState> emit) async {
    emit(
      state.copyWith(
        mode: event.mode,
        screen: ActivityScreen.rounds,
        currentRound: event.mode == ActivityMode.watch ? 0 : 1,
      ),
    );

    if (event.mode == ActivityMode.watch) {
      // Play audio and wait for completion
      await _playAudioAndWait("Let's watch together!");
      // Add small buffer after audio
      await Future.delayed(const Duration(milliseconds: 1000));
      add(StartRound(1));
    } else {
      add(StartRound(1));
    }
  }

  // Start Round
  void _onStartRound(StartRound event, Emitter<SaySState> emit) {
    emit(
      state.copyWith(
        currentRound: event.roundNumber,
        phase: RoundPhase.watch,
        showTryButton: false,
      ),
    );

    if (state.mode == ActivityMode.practice) {
      _startPracticeRound(event.roundNumber);
    } else {
      _startWatchRound(event.roundNumber);
    }
  }

  // Practice Round Flow
  void _startPracticeRound(int roundNumber) {
    final messages = [
      'Watch!... Sss!',
      'Watch again!... Sss!',
      'Last time! Watch... Sss!',
    ];
    _playAudio(messages[roundNumber - 1]);

    // Watch phase (5 seconds)
    _scheduleTimer(const Duration(seconds: 5), () {
      add(PhaseChanged(RoundPhase.tryIt));
    });
  }

  void _onPhaseChanged(PhaseChanged event, Emitter<SaySState> emit) {
    emit(state.copyWith(phase: event.phase));

    if (event.phase == RoundPhase.tryIt) {
      // Script specifies: Round 1 = "Now you try!", Rounds 2-3 = "You try!"
      final tryMessages = [
        'Now you try! .. Sss!', // Round 1
        'You try! .. Sss!', // Round 2
        'You try! .. Sss!', // Round 3
      ];
      _playAudio(tryMessages[state.currentRound - 1]);

      // Show button immediately
      emit(state.copyWith(showTryButton: true));
    }
  }

  void _onTryButtonAppeared(TryButtonAppeared event, Emitter<SaySState> emit) {
    emit(state.copyWith(showTryButton: true));
  }

  void _onTryCompleted(TryCompleted event, Emitter<SaySState> emit) async {
    _cancelTimer();
    emit(state.copyWith(phase: RoundPhase.feedback, showTryButton: false));

    final feedbackMessages = ['Good!', 'Great!', 'You did it!'];

    // Play audio
    _playAudio(feedbackMessages[state.currentRound - 1]);

    // Auto-advance after 5 seconds
    _scheduleTimer(const Duration(seconds: 3), () {
      add(RoundCompleted());
    });
  }

  void _onPlayWatchAudio(PlayWatchAudio event, Emitter<SaySState> emit) {
    // Play watch_sss.mp3 audio
    _playAudio('Watch!... Sss!');
  }

  void _onContinueToNextRound(
    ContinueToNextRound event,
    Emitter<SaySState> emit,
  ) {
    // User clicked Continue button, proceed to next round
    add(RoundCompleted());
  }

  void _onAutoAdvanceTriggered(
    AutoAdvanceTriggered event,
    Emitter<SaySState> emit,
  ) {
    if (state.phase == RoundPhase.tryIt) {
      add(TryCompleted());
    }
  }

  void _onRoundCompleted(RoundCompleted event, Emitter<SaySState> emit) {
    final updatedRounds = List<bool>.from(state.completedRounds);
    updatedRounds[state.currentRound - 1] = true;

    emit(state.copyWith(completedRounds: updatedRounds));

    if (state.currentRound < 3) {
      add(StartRound(state.currentRound + 1));
    } else {
      add(ShowAchievement());
    }
  }

  // Watch Round Flow
  void _startWatchRound(int roundNumber) {
    _playAudio('Sss!');

    _scheduleTimer(const Duration(seconds: 5), () {
      // Use event to update state instead of emit
      add(RoundCompleted());
    });
  }

  // Achievement Screen
  void _onShowAchievement(
    ShowAchievement event,
    Emitter<SaySState> emit,
  ) async {
    emit(state.copyWith(screen: ActivityScreen.achievement));

    final message = state.mode == ActivityMode.practice
        ? 'Great job! You practiced the S sound!' // Script specifies "the S sound"
        : 'You learned about the S sound!'; // Script specifies "the S sound"

    // Play audio and wait for completion
    await _playAudioAndWait(message);

    // No automatic transition - button on achievement screen will handle navigation
  }

  // Transition Screen
  void _onShowTransition(ShowTransition event, Emitter<SaySState> emit) async {
    emit(state.copyWith(screen: ActivityScreen.transition));

    // Play audio and wait for completion
    await _playAudioAndWait("Now let's meet letter S!");

    // Add 1.5 second delay after audio completes
    await Future.delayed(const Duration(milliseconds: 1500));

    // Navigate back to topic list will be handled in the screen
    debugPrint('✅ Topic 4 completed, ready to navigate back');
  }

  // Helper Methods
  void _scheduleTimer(Duration duration, Function callback) {
    _cancelTimer();
    _timer = Timer(duration, () => callback());
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  // Play audio without waiting for completion (fire and forget)
  Future<void> _playAudio(String text) async {
    debugPrint('🔊 Playing audio: $text');

    final audioPath = _getAudioPath(text);

    try {
      if (audioPath != null) {
        await _audioPlayer.stop(); // Stop any playing audio
        await _audioPlayer.play(AssetSource(audioPath));
        debugPrint('✅ Playing audio file: $audioPath');
      } else {
        debugPrint('⚠️ No audio file mapped for: $text');
      }
    } catch (e) {
      debugPrint('❌ Error playing audio: $e');
    }
  }

  // Play audio and wait for it to complete
  Future<void> _playAudioAndWait(String text) async {
    debugPrint('🔊 Playing audio (with wait): $text');

    final audioPath = _getAudioPath(text);

    try {
      if (audioPath != null) {
        await _audioPlayer.stop(); // Stop any playing audio
        await _audioPlayer.play(AssetSource(audioPath));
        debugPrint('✅ Playing audio file: $audioPath');

        // Wait for audio to complete
        await _audioPlayer.onPlayerComplete.first;
        debugPrint('✅ Audio completed: $audioPath');
      } else {
        debugPrint('⚠️ No audio file mapped for: $text');
      }
    } catch (e) {
      debugPrint('❌ Error playing audio: $e');
    }
  }

  // Get audio file path for a given text prompt
  String? _getAudioPath(String text) {
    // Map text prompts to actual audio files - NOW COMPLETE WITH ALL 13 FILES!
    final audioMap = <String, String>{
      // Opening & Watch mode intro
      "Let's watch together!": 'sounds/topic_4/lets_watch_together.mp3',

      // Watch phase prompts - NOW UNIQUE FOR EACH ROUND!
      'Watch!... Sss!': 'sounds/topic_4/watch_sss.mp3',
      'Watch again!... Sss!': 'sounds/topic_4/watch_again_sss.mp3',
      'Last time! Watch... Sss!': 'sounds/topic_4/last_time_watch_sss.mp3',

      // Try phase prompts - NOW UNIQUE FOR ROUNDS 2-3!
      'Now you try! .. Sss!': 'sounds/topic_4/now_you_try_say_sss.mp3',
      'You try! .. Sss!': 'sounds/topic_4/you_try_sss.mp3',

      // Feedback messages - NOW INDIVIDUAL FILES!
      'Good!': 'sounds/topic_4/good.mp3',
      'Great!': 'sounds/topic_4/great_you_did_it.mp3',
      'You did it!': 'sounds/topic_4/you_did_it.mp3',

      // Achievement messages - NOW DEDICATED FILES!
      'Great job! You practiced the S sound!':
          'sounds/topic_4/great_job_you_practiced_the_s_sound.mp3',
      'You learned about the S sound!':
          'sounds/topic_4/you_learned_about_the_s_sound.mp3',

      // Transition - NOW HAS ITS OWN FILE!
      "Now let's meet letter S!": 'sounds/topic_4/now_lets_meet_letter_s.mp3',

      // Watch mode specific
      'Sss!': 'sounds/topic_4/watch_sss.mp3',
    };

    return audioMap[text];
  }

  @override
  Future<void> close() {
    _cancelTimer();
    _audioPlayer.dispose();
    return super.close();
  }
}
