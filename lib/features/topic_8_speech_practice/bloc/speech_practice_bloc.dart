import 'dart:async';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/speech_practice_event.dart';
import '../models/speech_practice_state.dart';
import '../models/stt_mode.dart';
import '../repositories/stt_repository.dart';
import './STT/STTBloc/sttbloc_bloc.dart';

class SpeechPracticeBloc
    extends Bloc<SpeechPracticeEvent, SpeechPracticeState> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final STTBloc sttBloc;
  Timer? _recordingTimer;
  StreamSubscription? _amplitudeSubscription;
  StreamSubscription? _sttSubscription;
  String? _recordedAudioPath;

  SpeechPracticeBloc({required this.sttBloc})
    : super(SpeechPracticeState.initial()) {
    on<StartSpeakingModeEvent>(_onStartSpeakingMode);
    on<StartListenModeEvent>(_onStartListenMode);
    on<StartWordPracticeEvent>(_onStartWordPractice);
    on<StartRecordingEvent>(_onStartRecording);
    on<StopRecordingEvent>(_onStopRecording);
    on<SoundDetectedEvent>(_onSoundDetected);
    on<ProcessSpeechEvent>(_onProcessSpeech);
    on<NextWordEvent>(_onNextWord);
    on<PlayWordIntroEvent>(_onPlayWordIntro);
    on<ShowSummaryEvent>(_onShowSummary);
    on<ContinueFromSummaryEvent>(_onContinueFromSummary);
    on<GoBackEvent>(_onGoBack);
  }

  @override
  Future<void> close() {
    _recordingTimer?.cancel();
    _amplitudeSubscription?.cancel();
    _sttSubscription?.cancel();
    _recorder.dispose();
    _audioPlayer.dispose();
    return super.close();
  }

  // Audio playback method for topic_8 sounds
  Future<void> _playAudio(String audioFile, {int durationMs = 1000}) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.release(); // Release the previous audio source
      await _audioPlayer.play(AssetSource('sounds/topic_8/$audioFile'));
      // Wait for audio to complete
      await Future.delayed(Duration(milliseconds: durationMs));
    } catch (e) {
      print('Error playing audio: $e');
    }
  }

  // Audio playback method for root sounds folder
  Future<void> _playAudioFromRoot(
    String audioFile, {
    int durationMs = 1000,
  }) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.release(); // Release the previous audio source
      await _audioPlayer.play(AssetSource(audioFile));
      // Wait for audio to complete
      await Future.delayed(Duration(milliseconds: durationMs));
    } catch (e) {
      print('Error playing audio: $e');
    }
  }

  Future<void> _onStartSpeakingMode(
    StartSpeakingModeEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    emit(state.copyWith(phase: GamePhase.opening));
  }

  Future<void> _onStartListenMode(
    StartListenModeEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    emit(state.copyWith(phase: GamePhase.listenMode, isListenOnlyMode: true));
  }

  Future<void> _onStartWordPractice(
    StartWordPracticeEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    emit(
      state.copyWith(
        phase: GamePhase.wordReady,
        isRecording: false,
        hasSoundDetected: false,
        feedbackText: null,
        recognitionQuality: RecognitionQuality.none,
        attemptCount: 0,
        isSoundDetectedWhileRecording: false,
      ),
    );

    // Note: Audio will be played by WordReadyScreen after it's built
  }

  Future<void> _onStartRecording(
    StartRecordingEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    // Start recording phase
    emit(
      state.copyWith(
        phase: GamePhase.recording,
        isRecording: true,
        recognitionQuality: RecognitionQuality.none,
        isSoundDetectedWhileRecording: false,
      ),
    );

    // Start 8-second maximum recording timer
    _recordingTimer?.cancel();
    _recordingTimer = Timer(const Duration(seconds: 8), () {
      // Automatically stop recording after 8 seconds if still recording
      if (state.isRecording) {
        add(StopRecordingEvent());
      }
    });

    // Start actual audio recording
    try {
      if (await _recorder.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        _recordedAudioPath = '${dir.path}/speech_practice_recording.m4a';

        await _recorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: _recordedAudioPath!,
        );

        // Start continuous sound monitoring throughout the entire recording
        _startContinuousSoundMonitoring(emit);
      }
    } catch (e) {
      // Handle recording error silently
      print('Error starting recording: $e');
    }

    // Note: Recording continues until user releases the button or 8 seconds elapses
    // The StopRecordingEvent will handle the processing
  }

  void _startContinuousSoundMonitoring(Emitter<SpeechPracticeState> emit) {
    // Cancel any existing subscription
    _amplitudeSubscription?.cancel();

    // Calibration phase - measure noise floor
    final baseline = <double>[];
    bool calibrating = true;
    Timer(const Duration(milliseconds: 350), () {
      calibrating = false;
    });

    double noiseFloor = -60.0;
    int aboveThresholdMs = 0;
    bool soundDetected = false;

    // Listen to amplitude changes continuously
    _amplitudeSubscription = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 20))
        .listen((amplitude) {
          if (!state.isRecording) return;

          final db = _amplitudeToDb(amplitude);
          if (db == null || db <= -160.0 || db.isNaN) return;

          if (calibrating) {
            // Collect baseline noise samples
            baseline.add(db);
          } else {
            // First time after calibration, calculate noise floor
            if (noiseFloor == -60.0 && baseline.isNotEmpty) {
              baseline.sort();
              final idx = (0.60 * (baseline.length - 1)).round();
              noiseFloor = baseline[idx];
            }

            // Detection thresholds
            final riseGate = (noiseFloor + 10.0).clamp(-80.0, -5.0);
            final fallGate = (riseGate - 3.0).clamp(-90.0, -8.0);
            final absFloor = -45.0;

            // Track continuous sound above threshold
            if (db >= riseGate && db >= absFloor) {
              aboveThresholdMs += 20;
            } else if (db <= fallGate) {
              aboveThresholdMs = 0;
            }

            // Require at least 220ms of continuous sound to confirm detection
            if (aboveThresholdMs >= 220 && !soundDetected) {
              soundDetected = true;
              print('🎤 Sound detected! dB: $db, noise floor: $noiseFloor');
              // Use event instead of direct emit to avoid concurrent modification
              add(SoundDetectedEvent());
            }
          }
        });
  }

  Future<void> _onSoundDetected(
    SoundDetectedEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    // Only update if we're still recording and haven't detected sound yet
    if (state.isRecording && !state.isSoundDetectedWhileRecording) {
      emit(state.copyWith(isSoundDetectedWhileRecording: true));
    }
  }

  double? _amplitudeToDb(Amplitude? a) {
    if (a == null) return null;
    final v = a.current.toDouble();
    if (v.isNaN) return null;
    return v.clamp(-160.0, 0.0);
  }

  // Evaluate speech using STTBloc
  Future<void> _evaluateWithSTT(
    String targetWord,
    Emitter<SpeechPracticeState> emit,
  ) async {
    if (_recordedAudioPath == null) {
      print('❌ No recorded audio path available');
      return;
    }

    final audioFile = File(_recordedAudioPath!);
    if (!await audioFile.exists()) {
      print('❌ Audio file does not exist at path: $_recordedAudioPath');
      return;
    }

    print('🎯 Evaluating audio with STT: ${audioFile.path}');

    // Reset STT bloc before starting
    sttBloc.add(STTReset());

    // Submit to STT bloc for evaluation
    sttBloc.add(
      STTSubmit(
        mode: SttMode.wordConfidence,
        audioFile: audioFile,
        target: targetWord.toLowerCase(),
        passThreshold: 70.0, // 70% threshold for word confidence
      ),
    );

    // Listen for STT results
    _sttSubscription?.cancel();
    _sttSubscription = sttBloc.stream.listen((sttState) {
      if (sttState is STTSuccess) {
        print(
          '✅ STT Success: confidence=${sttState.confidencePercentage}%, isPass=${sttState.isPass}, detected="${sttState.detectedText}"',
        );

        // Map STT result to RecognitionQuality
        final quality = _mapSTTToQuality(
          targetWord: targetWord,
          detectedText: sttState.detectedText,
          confidence: sttState.confidencePercentage,
          isPass: sttState.isPass,
        );

        // Dispatch the process event with the result
        add(
          ProcessSpeechEvent(
            soundDetected: true,
            recognitionQuality: quality,
            confidence: sttState.confidencePercentage / 100.0,
          ),
        );
      } else if (sttState is STTFailure) {
        print('❌ STT Failure: ${sttState.message}');
        // Treat as green (same letter) on error
        add(
          ProcessSpeechEvent(
            soundDetected: true,
            recognitionQuality: RecognitionQuality.green,
            confidence: 0.5,
          ),
        );
      }
    });
  }

  // Map STT results to RecognitionQuality with ESL-optimized logic
  RecognitionQuality _mapSTTToQuality({
    required String targetWord,
    required String detectedText,
    required double confidence,
    required bool isPass,
  }) {
    final target = targetWord.toLowerCase();
    final detected = detectedText
        .toLowerCase()
        .replaceAll(RegExp(r'[.,!?]'), '')
        .trim();

    print(
      '📊 Mapping STT result: target="$target", detected="$detected", confidence=$confidence%, isPass=$isPass',
    );

    // Check if detected word matches target (case-insensitive, ignore punctuation)
    final isWordMatch = detected == target;

    // Get first letter of detected word
    final detectedFirstLetter = detected.isNotEmpty ? detected[0] : '';
    final targetFirstLetter = target.isNotEmpty ? target[0] : '';

    // GOLD: High confidence (70%+) OR word matches target
    if (confidence >= 70.0 || isWordMatch) {
      print(
        '⭐ GOLD: ${isWordMatch ? "Word match" : "High confidence ($confidence%)"} detected!',
      );
      return RecognitionQuality.gold;
    }

    // GREEN: Detected word starts with same letter as target (S)
    if (detectedFirstLetter == targetFirstLetter &&
        detectedFirstLetter.isNotEmpty) {
      print('🟢 GREEN: Word starts with same letter "$detectedFirstLetter"');
      return RecognitionQuality.green;
    }

    // BLUE: Totally different word (different first letter)
    print('🔵 BLUE: Different word detected');
    return RecognitionQuality.blue;
  }

  Future<void> _onStopRecording(
    StopRecordingEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    if (!state.isRecording) return;

    // Cancel the recording timer and amplitude monitoring
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;

    // Stop recording
    try {
      await _recorder.stop();
    } catch (e) {
      // Handle stop error
      print('Error stopping recording: $e');
    }

    emit(state.copyWith(isRecording: false));

    // Check if sound was detected during recording
    final soundDetected = state.isSoundDetectedWhileRecording;

    if (soundDetected) {
      // Sound detected - go straight to processing phase
      emit(
        state.copyWith(
          phase: GamePhase.processing,
          hasSoundDetected: true,
          feedbackText: 'Checking...',
        ),
      );

      // Use STT bloc for actual speech evaluation
      await _evaluateWithSTT(state.currentWord.word, emit);
    } else {
      // No sound detected - increment attempt count
      final newAttemptCount = state.attemptCount + 1;

      emit(
        state.copyWith(
          phase: GamePhase.noSound,
          hasSoundDetected: false,
          feedbackText: 'Try again! 💪',
          attemptCount: newAttemptCount,
        ),
      );

      // Play Audio #12: Gentle boop (no sound detected)
      await _playAudioFromRoot('sounds/oops.wav', durationMs: 300);

      // Wait brief moment to show feedback
      await Future.delayed(const Duration(milliseconds: 500));

      // Check if max attempts reached (2 attempts total)
      if (newAttemptCount >= 2) {
        // Max attempts reached - switch to Listen Mode for this word
        emit(state.copyWith(feedbackText: "That's okay! Let's listen! 👂"));

        // Play Audio #8: "You tried!" (using good_try.mp3 for now)
        await _playAudio('fail/good_try.mp3', durationMs: 800);

        await Future.delayed(const Duration(milliseconds: 500));

        // Play the word audio clearly (Audio #4, #5, or #6: "Sun!", "Snake!", "Sand!")
        // Capitalize first letter only (Sun.mp3, Snake.mp3, Sand.mp3)
        final word = state.currentWord.word;
        final wordCapitalized =
            word[0].toUpperCase() + word.substring(1).toLowerCase();
        try {
          await _playAudio('word_intros/$wordCapitalized.mp3', durationMs: 600);
        } catch (e) {
          print('Word audio not found: $wordCapitalized');
        }

        // Award RED star for 2 silence trials
        final updatedStars = List<StarType>.from(state.stars);
        updatedStars[state.currentWordIndex] = StarType.red;

        emit(
          state.copyWith(
            stars: updatedStars,
            recognitionQuality: RecognitionQuality.none,
            feedbackText: "Let's keep going!",
          ),
        );

        await Future.delayed(const Duration(milliseconds: 1500));

        // Move to next word
        add(NextWordEvent());
      } else {
        // First attempt failed - allow retry
        // Return to ready state for retry
        emit(state.copyWith(phase: GamePhase.wordReady, feedbackText: null));
      }
    }
  }

  Future<void> _onProcessSpeech(
    ProcessSpeechEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    final updatedStars = List<StarType>.from(state.stars);
    final wordName = state.currentWord.word;

    switch (event.recognitionQuality) {
      case RecognitionQuality.gold:
        // GOLD star - high confidence or word match
        updatedStars[state.currentWordIndex] = StarType.gold;
        emit(
          state.copyWith(
            phase: GamePhase.result,
            stars: updatedStars,
            feedbackText: '✨ $wordName! ✨',
            recognitionQuality: RecognitionQuality.gold,
          ),
        );

        // Play feedback audio: "Great!" (using good.mp3 for now)
        try {
          await _playAudio('success/good.mp3', durationMs: 500);
        } catch (e) {
          print('Success audio not found');
        }

        // Wait for GOLD animation sequence
        // Star fill (800ms) + audio (600ms) + glow (1500ms) + buffer (100ms) = 3000ms
        await Future.delayed(const Duration(milliseconds: 3000));
        break;

      case RecognitionQuality.green:
        // GREEN star - starts with same letter
        updatedStars[state.currentWordIndex] = StarType.green;
        emit(
          state.copyWith(
            phase: GamePhase.result,
            stars: updatedStars,
            feedbackText: 'Unclear word!',
            recognitionQuality: RecognitionQuality.green,
          ),
        );

        // Play feedback audio: "Great!" (using good.mp3 for now)
        try {
          await _playAudio('success/good.mp3', durationMs: 500);
        } catch (e) {
          print('Success audio not found');
        }

        // Wait for GREEN animation sequence
        // Star fill (800ms) + audio (600ms) + glow (1200ms) + buffer (100ms) = 2700ms
        await Future.delayed(const Duration(milliseconds: 2700));
        break;

      case RecognitionQuality.blue:
        // BLUE star - Different Word (spoke clearly but different word)
        updatedStars[state.currentWordIndex] = StarType.blue;
        emit(
          state.copyWith(
            phase: GamePhase.result,
            stars: updatedStars,
            feedbackText: 'Different Word!',
            recognitionQuality: RecognitionQuality.blue,
          ),
        );

        // Play feedback audio: Audio #8 "You tried!" (using good_try.mp3 for now)
        try {
          await _playAudio('fail/good_try.mp3', durationMs: 800);
        } catch (e) {
          print('Feedback audio not found');
        }

        // Wait for BLUE animation sequence
        // Star fill (800ms) + audio (600ms) + glow (1000ms) + buffer (100ms) = 2500ms
        await Future.delayed(const Duration(milliseconds: 2500));
        break;

      case RecognitionQuality.none:
        // Should not reach here
        break;
    }

    // Check if all words complete (0-indexed)
    if (state.currentWordIndex >= state.words.length - 1) {
      emit(state.copyWith(phase: GamePhase.achievement));
    } else {
      // Small delay before moving to next word
      await Future.delayed(const Duration(milliseconds: 300));

      // Auto-advance to next word directly without transition phase
      add(NextWordEvent());
    }
  }

  Future<void> _onNextWord(
    NextWordEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    // In listen-only mode, mark current word as gold before moving
    if (state.isListenOnlyMode && state.currentWordIndex < state.words.length) {
      final updatedStars = List<StarType>.from(state.stars);
      updatedStars[state.currentWordIndex] = StarType.gold;
      emit(state.copyWith(stars: updatedStars));
    }

    final newIndex = state.currentWordIndex + 1;

    // Check if all words complete
    if (newIndex >= state.words.length) {
      emit(state.copyWith(phase: GamePhase.achievement));
      return;
    }

    emit(
      state.copyWith(
        phase: GamePhase.wordReady,
        currentWordIndex: newIndex,
        isRecording: false,
        hasSoundDetected: false,
        feedbackText: null,
        recognitionQuality: RecognitionQuality.none,
        attemptCount: 0,
        isSoundDetectedWhileRecording: false,
      ),
    );

    // Note: Audio will be played by WordReadyScreen/ListenOnlyScreen after it's built
  }

  Future<void> _onPlayWordIntro(
    PlayWordIntroEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    // Play word-specific intro audio (Audio #4, #5, or #6: "Sun!", "Snake!", "Sand!")
    // Capitalize first letter only (Sun.mp3, Snake.mp3, Sand.mp3)
    final word = state.currentWord.word;
    final wordCapitalized =
        word[0].toUpperCase() + word.substring(1).toLowerCase();
    await _playAudio('word_intros/$wordCapitalized.mp3', durationMs: 600);
  }

  Future<void> _onShowSummary(
    ShowSummaryEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    emit(state.copyWith(phase: GamePhase.summary));
  }

  Future<void> _onContinueFromSummary(
    ContinueFromSummaryEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    emit(state.copyWith(phase: GamePhase.transition));
  }

  Future<void> _onGoBack(
    GoBackEvent event,
    Emitter<SpeechPracticeState> emit,
  ) async {
    // Navigate to previous phase based on current phase
    switch (state.phase) {
      case GamePhase.listenMode:
      case GamePhase.opening:
        // Go back to parent tip screen
        emit(state.copyWith(phase: GamePhase.parentTip));
        break;
      case GamePhase.wordReady:
      case GamePhase.recording:
      case GamePhase.soundDetected:
      case GamePhase.noSound:
      case GamePhase.processing:
      case GamePhase.result:
        // Go back to opening screen (or parent tip in listen mode)
        if (state.isListenOnlyMode) {
          emit(state.copyWith(phase: GamePhase.listenMode));
        } else {
          emit(state.copyWith(phase: GamePhase.opening));
        }
        break;
      default:
        // For other phases, do nothing (handled by Navigator.pop)
        break;
    }
  }
}
