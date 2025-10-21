import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import '../bloc/speech_practice_bloc.dart';
import '../models/speech_practice_event.dart';
import '../models/speech_practice_state.dart';
import '../models/word_model.dart';
import '../widgets/mic_button_with_states.dart';
import '../widgets/topic_8_star_row.dart';
import '../../../shared/widgets/topic_list_screen.dart';

class WordReadyScreen extends StatefulWidget {
  const WordReadyScreen({super.key});

  @override
  State<WordReadyScreen> createState() => _WordReadyScreenState();
}

class _WordReadyScreenState extends State<WordReadyScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late AnimationController _waveController;
  int _lastWordIndex = 0;
  int _lastPlayedIntroForIndex =
      -1; // Track which word index has had intro played

  @override
  void initState() {
    super.initState();
    _setupAnimations();

    // Play word intro after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<SpeechPracticeBloc>();
      final wordIndex = bloc.state.currentWordIndex;
      if (bloc.state.phase == GamePhase.wordReady &&
          _lastPlayedIntroForIndex != wordIndex) {
        _lastPlayedIntroForIndex = wordIndex;
        bloc.add(PlayWordIntroEvent());
      }
    });
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  void _resetAnimations() {
    _pulseController.reset();
    _pulseController.repeat(reverse: true);
    _glowController.reset();
    _waveController.reset();
    _waveController.repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _glowController.dispose();
    _waveController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<SpeechPracticeBloc>();
    final state = bloc.state;
    final currentWord = state.currentWord;

    // Check if word changed and play intro audio
    if (_lastWordIndex != state.currentWordIndex) {
      _lastWordIndex = state.currentWordIndex;
      _resetAnimations();

      // Play intro for new word if we haven't played it yet
      if (state.phase == GamePhase.wordReady &&
          _lastPlayedIntroForIndex != state.currentWordIndex) {
        _lastPlayedIntroForIndex = state.currentWordIndex;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            bloc.add(PlayWordIntroEvent());
          }
        });
      }
    }

    // Responsive sizing
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    final titleFontSize = isSmallScreen ? 24.0 : 28.0;
    final verticalPadding = isSmallScreen ? 2.0 : 4.0;

    return Stack(
      children: [
        Column(
          children: [
            // Parent notification banner (shows on retry)
            if (state.phase == GamePhase.noSound && state.attemptCount == 1)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC107).withOpacity(0.9),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '💡 Parent: Say it WITH them!',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF92400e),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            // Header with back button only
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: verticalPadding,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    color: const Color(0xFF524643),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => const TopicListScreen(),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),

            // Word display area
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    state.phase == GamePhase.result &&
                            state.feedbackText != null
                        ? state.feedbackText!
                        : 'Say ${currentWord.word}!',
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.bold,
                      color:
                          state.phase == GamePhase.result &&
                              (state.recognitionQuality ==
                                      RecognitionQuality.yellow ||
                                  state.recognitionQuality ==
                                      RecognitionQuality.blue)
                          ? const Color(
                              0xFFFFC107,
                            ) // Yellow/Blue uses warm color
                          : const Color(0xFFB93A14),
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 20 : 30),
                  // Word card with celebration overlay
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _buildWordCard(state, currentWord, isSmallScreen, bloc),
                      // Celebrations animation overlay for GOLD stars - positioned over card
                      if (state.phase == GamePhase.result &&
                          state.recognitionQuality == RecognitionQuality.gold)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: RepaintBoundary(
                              child: Transform.scale(
                                scale: 1.5,
                                child: Lottie.asset(
                                  'assets/images/celebrations.json',
                                  repeat: false,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: isSmallScreen ? 20 : 30),

                  // Star progress display showing earned stars
                  Topic8StarRow(totalStars: 4, starTypes: state.stars),

                  // Microphone button
                  _buildMicrophoneButton(state, bloc, isSmallScreen),

                  // Status text with sound waves
                  _buildStatusWidget(state, isSmallScreen),

                  Spacer(),
                ],
              ),
            ),

            SizedBox(height: isSmallScreen ? 8 : 12),
          ],
        ),
      ],
    );
  }

  Widget _buildWordCard(
    SpeechPracticeState state,
    WordModel currentWord,
    bool isSmallScreen,
    SpeechPracticeBloc bloc,
  ) {
    // Add sparkle/glow effect for recognition result
    BoxDecoration decoration = BoxDecoration(
      color: Colors.white.withOpacity(0.95),
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 12,
          spreadRadius: 2,
        ),
      ],
    );

    // Add glow effect for gold recognition (sparkles)
    if (state.recognitionQuality == RecognitionQuality.gold) {
      decoration = BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.7),
            blurRadius: 30,
            spreadRadius: 10,
          ),
          BoxShadow(
            color: const Color(0xFFFFAA00).withOpacity(0.5),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      );
    } else if (state.recognitionQuality == RecognitionQuality.yellow) {
      // Gentle glow for yellow stars
      decoration = BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFC107).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      );
    } else if (state.recognitionQuality == RecognitionQuality.blue) {
      // Highlight with blue glow for blue stars (teaching mode)
      decoration = BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF42A5F5), width: 3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF42A5F5).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      );
    }

    // Use regular Container (no animation) - stays same size
    final emojiSize = isSmallScreen ? 100.0 : 120.0;
    final cardPadding = isSmallScreen ? 20.0 : 30.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Main tappable container
        GestureDetector(
          onTap: () {
            // Play word audio when tapped (e.g., "Say Sun!", "Say Snake!")
            bloc.add(PlayWordIntroEvent());
          },
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: EdgeInsets.all(cardPadding),
            decoration: decoration,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Word emoji/image - pulse 2 times during result
                _PulsingEmoji(
                  emoji: currentWord.emoji,
                  shouldPulse: state.phase == GamePhase.result,
                  size: emojiSize,
                ),
              ],
            ),
          ),
        ),
        // Speaker icon at bottom right
        Positioned(
          right: 30,
          bottom: 10,
          child: GestureDetector(
            onTap: () {
              // Play word audio when speaker icon is tapped
              bloc.add(PlayWordIntroEvent());
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFF8A65),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.volume_up, color: Colors.white, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMicrophoneButton(
    SpeechPracticeState state,
    SpeechPracticeBloc bloc,
    bool isSmallScreen,
  ) {
    // Map game phase to button state
    MicButtonState buttonState;

    switch (state.phase) {
      case GamePhase.wordReady:
        buttonState = MicButtonState.ready;
        break;
      case GamePhase.recording:
        if (state.isSoundDetectedWhileRecording) {
          buttonState = MicButtonState.soundDetected;
        } else {
          buttonState = MicButtonState.recording;
        }
        break;
      case GamePhase.soundDetected:
        buttonState = MicButtonState.soundDetected;
        break;
      case GamePhase.noSound:
        buttonState = MicButtonState.noSound;
        break;
      case GamePhase.processing:
        buttonState = MicButtonState.processing;
        break;
      case GamePhase.result:
        buttonState = MicButtonState.result;
        break;
      default:
        buttonState = MicButtonState.ready;
    }

    return MicButtonWithStates(
      state: buttonState,
      recordingProgress: 0.5, // TODO: Calculate actual progress if needed
      onPressStart: state.phase == GamePhase.wordReady
          ? () => bloc.add(StartRecordingEvent())
          : null,
      onPressEnd: state.isRecording
          ? () => bloc.add(StopRecordingEvent())
          : null,
    );
  }

  Widget _buildStatusWidget(SpeechPracticeState state, bool isSmallScreen) {
    // Fixed height container to prevent shaking
    // Recording phase needs more height for waves + text
    final statusHeight = state.phase == GamePhase.recording
        ? (isSmallScreen ? 78.0 : 86.0)
        : (isSmallScreen ? 36.0 : 40.0);
    return SizedBox(
      height: statusHeight,
      child: Center(child: _buildStatusContent(state, isSmallScreen)),
    );
  }

  Widget _buildStatusContent(SpeechPracticeState state, bool isSmallScreen) {
    final statusFontSize = isSmallScreen ? 14.0 : 16.0;

    switch (state.phase) {
      case GamePhase.wordReady:
        return Text(
          'Press and hold to speak',
          style: TextStyle(
            fontSize: statusFontSize,
            color: const Color(0xFF524643),
            fontWeight: FontWeight.w500,
          ),
        );
      case GamePhase.recording:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Fixed height to prevent shaking
            SizedBox(
              height: isSmallScreen ? 32 : 40,
              child: _buildSoundWaves(isSmallScreen),
            ),
            const SizedBox(height: 8),
            Text(
              'Listening... ',
              style: TextStyle(
                fontSize: statusFontSize,
                color: state.isSoundDetectedWhileRecording
                    ? Colors.green
                    : Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      case GamePhase.soundDetected:
        // Don't show text, just show green microphone
        return Text(
          'Listening...',
          style: TextStyle(
            fontSize: statusFontSize,
            color: Colors.green,
            fontWeight: FontWeight.bold,
          ),
        );
      case GamePhase.noSound:
        return Text(
          'Silence Detected! Try again!',
          style: TextStyle(
            fontSize: statusFontSize,
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        );
      case GamePhase.processing:
        return Text(
          'Checking...',
          style: TextStyle(
            fontSize: statusFontSize,
            color: Colors.orange,
            fontWeight: FontWeight.bold,
          ),
        );
      case GamePhase.result:
        // Star animation is now shown in the star row itself
        return const SizedBox.shrink();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSoundWaves(bool isSmallScreen) {
    final bloc = context.watch<SpeechPracticeBloc>();
    final state = bloc.state;
    final waveColor = state.isSoundDetectedWhileRecording
        ? Colors.green
        : Colors.blue;

    final baseHeight = isSmallScreen ? 16.0 : 20.0;
    final waveWidth = isSmallScreen ? 3.0 : 4.0;

    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(5, (index) {
            final delay = index * 0.2;
            final animValue = (_waveController.value + delay) % 1.0;
            final height =
                baseHeight + (1 - (animValue - 0.5).abs() * 2) * baseHeight;

            return Container(
              width: waveWidth,
              height: height,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: waveColor,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }
}

// Pulsing emoji widget that pulses 2 times
class _PulsingEmoji extends StatefulWidget {
  final String emoji;
  final bool shouldPulse;
  final double size;

  const _PulsingEmoji({
    required this.emoji,
    required this.shouldPulse,
    this.size = 120.0,
  });

  @override
  State<_PulsingEmoji> createState() => _PulsingEmojiState();
}

class _PulsingEmojiState extends State<_PulsingEmoji>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400), // 400ms per pulse
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.15,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(_PulsingEmoji oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shouldPulse && !oldWidget.shouldPulse) {
      // Start pulsing 2 times
      _pulseEmoji();
    } else if (!widget.shouldPulse && oldWidget.shouldPulse) {
      // Reset when not pulsing
      _controller.reset();
    }
  }

  Future<void> _pulseEmoji() async {
    // Pulse 1
    await _controller.forward();
    await _controller.reverse();

    // Small delay between pulses
    await Future.delayed(const Duration(milliseconds: 100));

    // Pulse 2
    await _controller.forward();
    await _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Always wrap in a SizedBox to maintain consistent space
    return SizedBox(
      height: widget.size * 1.4, // Increased height to prevent cropping
      child: Center(
        child: widget.shouldPulse
            ? AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Text(
                      widget.emoji,
                      style: TextStyle(fontSize: widget.size),
                    ),
                  );
                },
              )
            : Text(widget.emoji, style: TextStyle(fontSize: widget.size)),
      ),
    );
  }
}
