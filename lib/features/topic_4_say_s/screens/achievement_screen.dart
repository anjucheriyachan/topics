import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:lottie/lottie.dart';
import '../bloc/say_s_bloc.dart';
import '../bloc/say_s_state.dart';
import '../models/say_s_models.dart';
import '../widgets/progress_circles_widget.dart';
import '../../../shared/widgets/topic_list_screen.dart';

class AchievementScreen extends StatefulWidget {
  const AchievementScreen({super.key});

  @override
  State<AchievementScreen> createState() => _AchievementScreenState();
}

class _AchievementScreenState extends State<AchievementScreen>
    with TickerProviderStateMixin {
  late AnimationController _jumpController;
  late AnimationController _arrowController;
  late AudioPlayer _audioPlayer;
  bool _showButton = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    // Jump animation for character
    _jumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    // Arrow animation for button
    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // Wait for achievement audio to complete before showing button
    _waitForAchievementAudioCompletion();
  }

  Future<void> _waitForAchievementAudioCompletion() async {
    // Wait for the achievement audio to complete
    // The audio "you learned about the s sound" or "great job you practiced the s sound" is playing
    // These audio files are approximately 3-4 seconds long
    await Future.delayed(const Duration(seconds: 4));

    if (mounted) {
      setState(() {
        _showButton = true;
      });
      // Stop the jumping animation when button appears
      _jumpController.stop();
      _playButtonAudio();
    }
  }

  Future<void> _playButtonAudio() async {
    try {
      // Play "Now let's meet letter S!" audio
      await _audioPlayer.play(
        AssetSource('sounds/topic_4/now_lets_meet_letter_s.mp3'),
      );
    } catch (e) {
      debugPrint('Error playing button audio: $e');
    }
  }

  @override
  void dispose() {
    _jumpController.dispose();
    _arrowController.dispose();
    _audioPlayer.dispose();
    super.dispose();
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
    return BlocBuilder<SaySBloc, SaySState>(
      builder: (context, state) {
        return Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/yellowBackGround.webp'),
              fit: BoxFit.cover,
            ),
          ),
          child: Stack(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Title - Design spec: 32px for celebration
                      const Text(
                        'Great Job!',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB93A14), // Dark Red from palette
                          letterSpacing: 0.5,
                        ),
                      ),

                      // Progress stars - Design spec: 30x30px
                      const ProgressCircles(
                        completedRounds: [true, true, true],
                        showGlow: true,
                        animatingIndex:
                            null, // No animation on achievement screen
                        currentRound: 3, // All rounds completed
                      ),

                      // Character container - Design spec: 100x100px for achievement screen

                      // Happy AptY character (jumps only before button appears)
                      AnimatedBuilder(
                        animation: _jumpController,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: _showButton
                                ? Offset
                                      .zero // Stop jumping when button appears
                                : Offset(0, -10 * _jumpController.value),
                            child: SizedBox(
                              width: 150,
                              height: 150,
                              child: Image.asset(
                                'assets/images/happy.webp',
                                fit: BoxFit.contain,
                              ),
                            ),
                          );
                        },
                      ),

                      // Success message - Design spec: 24px
                      Text(
                        'You ${state.mode == ActivityMode.practice ? "practiced" : "learned about"} the S sound!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB93A14), // Dark Red
                        ),
                      ),

                      // Button to continue (always reserves space, animates in when _showButton is true)
                      Center(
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
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        "Now let's meet letter S!",
                                        style: TextStyle(
                                          fontSize: 20,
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
                                              Icons.arrow_forward_ios_outlined,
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

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Celebrations Lottie animation overlay - plays only once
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
      },
    );
  }
}
