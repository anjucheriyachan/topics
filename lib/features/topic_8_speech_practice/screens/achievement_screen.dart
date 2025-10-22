import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:lottie/lottie.dart';
import '../bloc/speech_practice_bloc.dart';
import '../models/speech_practice_event.dart';
import '../widgets/topic_8_star_row.dart';
import '../../../shared/widgets/topic_list_screen.dart';

class AchievementScreen extends StatefulWidget {
  const AchievementScreen({super.key});

  @override
  State<AchievementScreen> createState() => _AchievementScreenState();
}

class _AchievementScreenState extends State<AchievementScreen>
    with TickerProviderStateMixin {
  late AudioPlayer _audioPlayer;
  bool _hasPlayedAudio = false;
  late AnimationController _zoomController;
  late AnimationController _jumpController;
  late AnimationController _starPulseController;
  late AnimationController _arrowController;
  int _currentZoomIndex = 0;
  bool _showButton = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    // Zoom animation for images (repeats)
    _zoomController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1000),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            setState(() {
              _currentZoomIndex = (_currentZoomIndex + 1) % 3;
            });
            _zoomController.forward(from: 0);
          }
        });

    // Jump animation for character
    _jumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    // Pulse animation for stars
    _starPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    // Arrow animation for button
    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _playAchievementAudio();
    _zoomController.forward();

    // Wait for achievement audio to complete before showing main button
    _waitForAchievementAudioCompletion();

    // Auto-advance after 7 seconds if no button tapped
    Future.delayed(const Duration(seconds: 7), () {
      if (mounted && !_showButton) {
        _handleButtonPress();
      }
    });
  }

  Future<void> _waitForAchievementAudioCompletion() async {
    // Wait for the achievement audio to complete
    // "Wonderful! You practiced S words!" is approximately 3 seconds long
    await Future.delayed(const Duration(seconds: 4));

    if (mounted) {
      // End all animations gracefully - reset to neutral positions
      await _stopAnimationsGracefully();

      setState(() {
        _showButton = true;
      });
      _playButtonAudio();
    }
  }

  Future<void> _stopAnimationsGracefully() async {
    // Reset jump controller to bottom position (value 0)
    _jumpController.reset();

    // Reset zoom controller to neutral (no zoom)
    _zoomController.reset();

    // Reset star pulse to normal size (value 0)
    _starPulseController.reset();

    // Give a brief moment for the reset to render
    await Future.delayed(const Duration(milliseconds: 100));
  }

  Future<void> _playButtonAudio() async {
    try {
      // Play "Now let's play a listening game!" audio
      await _audioPlayer.play(
        AssetSource('sounds/topic_8/finish/transition.mp3'),
      );
    } catch (e) {
      debugPrint('Error playing button audio: $e');
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _zoomController.dispose();
    _jumpController.dispose();
    _starPulseController.dispose();
    _arrowController.dispose();
    super.dispose();
  }

  Future<void> _playAchievementAudio() async {
    if (_hasPlayedAudio) return;

    try {
      // Play "Wonderful! You practiced S words!"
      await _audioPlayer.play(
        AssetSource('sounds/topic_8/finish/achievement.mp3'),
      );
      _hasPlayedAudio = true;
      await Future.delayed(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Error playing achievement audio: $e');
    }
  }

  void _handleSeeDetails() {
    // Go to Summary screen
    if (mounted) {
      context.read<SpeechPracticeBloc>().add(ShowSummaryEvent());
    }
  }

  Future<void> _handleButtonPress() async {
    try {
      // Play transition whoosh sound
      await _audioPlayer.play(AssetSource('sounds/transition_whoosh.mp3'));

      // Wait for transition sound to complete before transitioning
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      debugPrint('Error playing transition audio: $e');
    }

    // Navigate to TopicListScreen
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const TopicListScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SpeechPracticeBloc>().state;

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/yellowBackGround.webp'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              // Header with back button
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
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
              ),

              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // Title: Wonderful! 🎉
                      const Text(
                        '🎉 Wonderful! 🎉',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB93A14),
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 20),

                      // Apty - FULL SIZE center
                      // Jumping, clapping, celebrating!
                      AnimatedBuilder(
                        animation: _jumpController,
                        builder: (context, child) {
                          // When button shows, character is at resting position (offset = 0)
                          final jumpOffset = _showButton
                              ? 0.0
                              : -10 * _jumpController.value;
                          return Transform.translate(
                            offset: Offset(0, jumpOffset),
                            child: SizedBox(
                              height: 140,
                              child: Image.asset(
                                'assets/images/happy.webp',
                                fit: BoxFit.contain,
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Star display with colors earned (GOLD/YELLOW/BLUE mix)
                      // Only in speaking mode
                      if (!state.isListenOnlyMode) ...[
                        AnimatedBuilder(
                          animation: _starPulseController,
                          builder: (context, child) {
                            // Stars pulse and sparkle - stops at normal size when button shows
                            final scale = _showButton
                                ? 1.0
                                : 1.0 + (_starPulseController.value * 0.15);
                            return Transform.scale(
                              scale: scale,
                              child: Topic8StarRow(
                                totalStars: state.stars.length,
                                size: 36,
                                spacing: 8,
                                starTypes: state.stars,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 30),
                      ],

                      if (state.isListenOnlyMode) const SizedBox(height: 20),

                      // 3 images in arc below Apty (Sun, Snake, Sand)
                      // All glowing and pulsing
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(3, (index) {
                            return _buildAnimatedImage(
                              state.words[index].emoji,
                              index,
                            );
                          }),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // "You practiced S words!" text (or "listened" for listen-only mode)
                      Text(
                        state.isListenOnlyMode
                            ? 'You listened to S words!'
                            : 'You practiced S words!',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF524643),
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 20),

                      // See Details button - fixed height, visible from start
                      if (!state.isListenOnlyMode)
                        SizedBox(
                          height: 50,
                          child: Center(
                            child: TextButton.icon(
                              onPressed: _handleSeeDetails,
                              icon: const Icon(Icons.family_restroom, size: 20),
                              label: const Text(
                                'See Details',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF524643),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                backgroundColor: Colors.white.withOpacity(0.9),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: const BorderSide(
                                    color: Color(0xFFB93A14),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 10),

                      // Button to continue - fixed height to prevent jumping
                      SizedBox(
                        height: 90,
                        child: Center(
                          child: IgnorePointer(
                            ignoring: !_showButton,
                            child: AnimatedScale(
                              scale: _showButton ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.elasticOut,
                              child: AnimatedOpacity(
                                opacity: _showButton ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 400),
                                child: GestureDetector(
                                  onTap: _handleButtonPress,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 30,
                                      vertical: 15,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF8A65),
                                      borderRadius: BorderRadius.circular(30),
                                      // boxShadow: [
                                      //   BoxShadow(
                                      //     color: Colors.black.withOpacity(0.2),
                                      //     blurRadius: 10,
                                      //     spreadRadius: 2,
                                      //   ),
                                      // ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          "Let's play a listening game!",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        AnimatedBuilder(
                                          animation: _arrowController,
                                          builder: (context, child) {
                                            return Transform.translate(
                                              offset: Offset(
                                                _arrowController.value * 10,
                                                0,
                                              ),
                                              child: const Icon(
                                                Icons
                                                    .arrow_forward_ios_outlined,
                                                color: Colors.white,
                                                size: 22,
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Confetti overlay - plays only once
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: Lottie.asset(
                  'assets/images/celebrations.json',
                  repeat: false,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedImage(String emoji, int index) {
    return AnimatedBuilder(
      animation: _zoomController,
      builder: (context, child) {
        // When button shows, all emojis are at normal size with uniform shadow
        final isZooming = !_showButton && _currentZoomIndex == index;
        final scale = isZooming ? (1.0 + _zoomController.value * 0.3) : 1.0;

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  // When button shows, all emojis have uniform shadow
                  color: _showButton
                      ? Colors.black.withOpacity(0.15)
                      : isZooming
                      ? const Color(0xFFFFD700).withOpacity(0.6)
                      : Colors.black.withOpacity(0.15),
                  blurRadius: _showButton ? 10 : (isZooming ? 20 : 10),
                  spreadRadius: _showButton ? 0 : (isZooming ? 3 : 0),
                ),
              ],
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 32)),
            ),
          ),
        );
      },
    );
  }
}
