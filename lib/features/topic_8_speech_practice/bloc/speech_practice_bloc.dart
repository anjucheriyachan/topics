import 'dart:async';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/speech_practice_event.dart';
import '../models/speech_practice_state.dart';

class SpeechPracticeBloc
    extends Bloc<SpeechPracticeEvent, SpeechPracticeState> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _recordingTimer;
  StreamSubscription? _amplitudeSubscription;

  SpeechPracticeBloc() : super(SpeechPracticeState.initial()) {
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
        final path = '${dir.path}/speech_practice_recording.m4a';

        await _recorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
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

  // Simulate speech recognition with ESL-optimized logic
  // In production, this would integrate with SpeechSuper or Google Speech-to-Text API
  _RecognitionResult _simulateRecognition(String targetWord) {
    final random = Random();
    final confidence = random.nextDouble();

    // Simulate recognized text with ESL variations
    final simulatedRecognitions = _getESLVariations(targetWord);
    final recognizedText =
        simulatedRecognitions[random.nextInt(simulatedRecognitions.length)];

    // Use ESL-optimized evaluation
    final quality = _evaluateWordESL(targetWord, recognizedText, confidence);

    return _RecognitionResult(quality: quality, confidence: confidence);
  }

  // Get ESL variations for a word (common mispronunciations)
  List<String> _getESLVariations(String targetWord) {
    switch (targetWord.toLowerCase()) {
      case 'sun':
        return ['sun', 'suhn', 'san', 'sahn', 'suh-n', 'son'];
      case 'snake':
        return ['snake', 'snayk', 'sinake', 'esnake', 'senake', 'snek', 'sneh'];
      case 'sand':
        return ['sand', 'sahnd', 'saand', 'send', 'sandt', 'sen'];
      default:
        return [targetWord];
    }
  }

  // ESL-optimized evaluation function
  RecognitionQuality _evaluateWordESL(
    String target,
    String recognized,
    double confidence,
  ) {
    target = target.toLowerCase();
    recognized = recognized.toLowerCase();

    // Check if recognized text starts with 's' sound
    final hasS = recognized.startsWith(RegExp(r's|sh|th'));

    // GOLD Tier - Strong match (50%+ confidence)
    if (confidence >= 0.50) {
      // Direct match or close ESL variation
      if (_fuzzyMatch(target, recognized) >= 0.60) {
        return RecognitionQuality.gold;
      }
    }

    // ESL-specific patterns for GOLD (even with lower confidence)
    if (target == 'sun') {
      // Accept common ESL variations: "Sun", "Suhn", "San", "Sahn"
      if (RegExp(r'^s[uʌaɔ][hn]?$').hasMatch(recognized) &&
          confidence >= 0.40) {
        return RecognitionQuality.gold;
      }
    }

    if (target == 'snake') {
      // Accept: "Snake", "Sinake", "Esnake", "Snek"
      if (RegExp(r'^(si|se|es)?n[aeiæ][kgq]$').hasMatch(recognized) && hasS) {
        return RecognitionQuality.gold;
      }
    }

    if (target == 'sand') {
      // Accept: "Sand", "Saand", "Send", "Sandt"
      if (RegExp(r'^s[aæɑ][nmŋ][dtðṭ]?$').hasMatch(recognized) &&
          confidence >= 0.40) {
        return RecognitionQuality.gold;
      }
    }

    // GREEN Tier - Unclear (has S sound but unclear)
    if (hasS && confidence >= 0.20) {
      return RecognitionQuality.green;
    }

    // BLUE Tier - Different Word (spoke clearly but different word)
    if (confidence >= 0.30 && !hasS) {
      return RecognitionQuality.blue;
    }

    // Default to GREEN (benefit of doubt)
    return RecognitionQuality.green;
  }

  // Fuzzy string matching (Levenshtein-like)
  double _fuzzyMatch(String s1, String s2) {
    if (s1 == s2) return 1.0;

    final maxLen = s1.length > s2.length ? s1.length : s2.length;
    if (maxLen == 0) return 1.0;

    int distance = 0;
    for (int i = 0; i < maxLen; i++) {
      if (i >= s1.length || i >= s2.length || s1[i] != s2[i]) {
        distance++;
      }
    }

    return 1.0 - (distance / maxLen);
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

      // Simulate processing delay
      await Future.delayed(const Duration(seconds: 1));

      // Determine recognition quality using simulated ESL-aware logic
      // In production, this would call actual speech recognition API
      final recognitionResult = _simulateRecognition(state.currentWord.word);

      add(
        ProcessSpeechEvent(
          soundDetected: true,
          recognitionQuality: recognitionResult.quality,
          confidence: recognitionResult.confidence,
        ),
      );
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

      // Play "try again" audio (boop sound using oops.wav)
      await _playAudioFromRoot('sounds/oops.wav', durationMs: 500);

      // Wait brief moment to show feedback
      await Future.delayed(const Duration(milliseconds: 500));

      // Check if max attempts reached (2 attempts total)
      if (newAttemptCount >= 2) {
        // Max attempts reached - switch to Listen Mode for this word
        emit(state.copyWith(feedbackText: "That's okay! Let's listen! 👂"));

        // Play "You tried!" audio
        await _playAudio('fail/good_try.mp3', durationMs: 800);

        await Future.delayed(const Duration(milliseconds: 500));

        // Play the word audio clearly (e.g., "Sun!")
        final wordNameLower = state.currentWord.word.toLowerCase();
        try {
          await _playAudio(
            'word_intros/say_$wordNameLower.mp3',
            durationMs: 600,
          );
        } catch (e) {
          print('Word audio not found: $wordNameLower');
        }

        // Award BLUE star for participation
        final updatedStars = List<StarType>.from(state.stars);
        updatedStars[state.currentWordIndex] = StarType.blue;

        emit(
          state.copyWith(
            stars: updatedStars,
            recognitionQuality: RecognitionQuality.blue,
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
        // GOLD star - word recognized (50%+ confidence)
        updatedStars[state.currentWordIndex] = StarType.gold;
        emit(
          state.copyWith(
            phase: GamePhase.result,
            stars: updatedStars,
            feedbackText: '✨ $wordName! ✨',
            recognitionQuality: RecognitionQuality.gold,
          ),
        );

        // Play feedback audio: "Great!" (or use existing success audio)
        final wordNameLower = wordName.toLowerCase();
        // Try to play word-specific audio, fallback to generic
        try {
          await _playAudio(
            'success/${wordNameLower}_good.mp3',
            durationMs: 1500,
          );
        } catch (e) {
          // If specific audio doesn't exist, use generic feedback
          print('Word-specific audio not found, using generic feedback');
        }

        // Wait for GOLD animation sequence (3.5s total)
        await Future.delayed(const Duration(milliseconds: 3500));
        break;

      case RecognitionQuality.green:
        // GREEN star - Unclear (has S sound but unclear)
        updatedStars[state.currentWordIndex] = StarType.green;
        emit(
          state.copyWith(
            phase: GamePhase.result,
            stars: updatedStars,
            feedbackText: 'Unclear! ✓',
            recognitionQuality: RecognitionQuality.yellow,
          ),
        );

        // Play feedback audio: "Great!" (same as GOLD per script)
        try {
          await _playAudio('fail/good_try.mp3', durationMs: 1000);
        } catch (e) {
          print('Feedback audio not found');
        }

        // Wait for GREEN feedback (1.5s total)
        await Future.delayed(const Duration(milliseconds: 1500));
        break;

      case RecognitionQuality.blue:
        // BLUE star - Different Word (spoke clearly but different word)
        updatedStars[state.currentWordIndex] = StarType.blue;
        emit(
          state.copyWith(
            phase: GamePhase.result,
            stars: updatedStars,
            feedbackText: 'Different Word! ✓',
            recognitionQuality: RecognitionQuality.blue,
          ),
        );

        // Play feedback audio: "You tried!"
        try {
          await _playAudio('fail/good_try.mp3', durationMs: 1000);
        } catch (e) {
          print('Feedback audio not found');
        }

        // Wait for BLUE feedback (1.5s total)
        await Future.delayed(const Duration(milliseconds: 1500));
        break;

      case RecognitionQuality.none:
        // Should not reach here
        break;
    }

    // Check if all words complete (changed from 4 to 2 for 3 words, 0-indexed)
    if (state.currentWordIndex >= 2) {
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
    // Play word-specific intro audio: "Say [word]!"
    final wordName = state.currentWord.word.toLowerCase();
    await _playAudio('word_intros/say_$wordName.mp3', durationMs: 1500);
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

// Helper class for speech recognition results
class _RecognitionResult {
  final RecognitionQuality quality;
  final double confidence;

  _RecognitionResult({required this.quality, required this.confidence});
}
