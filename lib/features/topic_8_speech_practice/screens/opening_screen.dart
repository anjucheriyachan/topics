import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import '../bloc/speech_practice_bloc.dart';
import '../models/speech_practice_event.dart';
import '../widgets/stars_display_widget.dart';
import '../../../shared/widgets/topic_list_screen.dart';

class OpeningScreen extends StatefulWidget {
  const OpeningScreen({super.key});

  @override
  State<OpeningScreen> createState() => _OpeningScreenState();
}

class _OpeningScreenState extends State<OpeningScreen>
    with TickerProviderStateMixin {
  late AudioPlayer _audioPlayer;
  bool _hasPlayedAudio = false;
  late AnimationController _fadeController;
  late AnimationController _bounceController;
  late AnimationController _micPulseController;
  late AnimationController _handController;
  late AnimationController _bubbleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _bounceAnimation;
  late Animation<double> _micPulseAnimation;
  bool _showVisualDemo = false;
  bool _showHand = false;
  bool _showBubble = false;
  bool _micGlowing = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    // Fade in animation (0-0.3s)
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    // Bounce animation for Apty (0.3s)
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.bounceOut),
    );

    // Microphone pulse animation
    _micPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _micPulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _micPulseController, curve: Curves.easeInOut),
    );

    // Hand animation
    _handController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Bubble animation
    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _startAnimationSequence();
  }

  Future<void> _startAnimationSequence() async {
    // 0:00.0 - Fade in from white (0.3s)
    _fadeController.forward();
    await Future.delayed(const Duration(milliseconds: 300));

    // 0:00.3 - Apty appears with bounce
    _bounceController.forward();
    await Future.delayed(const Duration(milliseconds: 500));

    // Play Audio #1: "Let's practice S words!"
    _playOpeningAudio();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _fadeController.dispose();
    _bounceController.dispose();
    _micPulseController.dispose();
    _handController.dispose();
    _bubbleController.dispose();
    super.dispose();
  }

  Future<void> _playOpeningAudio() async {
    if (_hasPlayedAudio) return;
    _hasPlayedAudio = true;

    try {
      // Audio #1: "Let's practice S words!"
      await _audioPlayer.play(AssetSource('sounds/topic_8/intro/opening.mp3'));
      await Future.delayed(const Duration(milliseconds: 1500));

      // 0.5 second pause
      await Future.delayed(const Duration(milliseconds: 500));

      // Show visual demo
      if (mounted) {
        setState(() => _showVisualDemo = true);
      }
      await Future.delayed(const Duration(milliseconds: 300));

      // Show animated hand
      if (mounted) {
        setState(() => _showHand = true);
        _handController.forward();
      }
      await Future.delayed(const Duration(milliseconds: 500));

      // Show speech bubble "Sun!" and mic glows
      if (mounted) {
        setState(() {
          _showBubble = true;
          _micGlowing = true;
        });
        _bubbleController.forward();
      }
      await Future.delayed(const Duration(milliseconds: 400));

      // Audio #2: "Press the mic and say the word!"
      await _audioPlayer.play(
        AssetSource('sounds/topic_8/intro/press_mic.mp3'),
      );
      await Future.delayed(const Duration(milliseconds: 2000));

      // Microphone pulses gently (already animating)
    } catch (e) {
      debugPrint('Error playing opening audio: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          // Header with back button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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

          // Title: 🎤 Say S Words!
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '🎤 Say S Words!',
              style: TextStyle(
                fontSize: isSmallScreen ? 26 : 32,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFB93A14),
                letterSpacing: 0.5,
              ),
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Apty center, full size - with bounce animation
                  ScaleTransition(
                    scale: _bounceAnimation,
                    child: Container(
                      width: isSmallScreen ? 160 : 200,
                      height: isSmallScreen ? 160 : 200,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        shape: BoxShape.circle,
                        // boxShadow: [
                        //   BoxShadow(
                        //     color: Colors.black.withOpacity(0.15),
                        //     blurRadius: 30,
                        //     spreadRadius: 8,
                        //   ),
                        // ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.mic,
                              size: isSmallScreen ? 70 : 90,
                              color: const Color(0xFFB93A14),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '😄',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 32 : 40,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // "Let's practice together!" message
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Text(
                      '"Let\'s practice together!"',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 16 : 18,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: const Color(0xFF524643),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Stars display: ⭐ ☆☆☆ (3 stars empty)
                  const StarsDisplay(),

                  SizedBox(height: isSmallScreen ? 30 : 40),

                  // Visual Demo Section
                  if (_showVisualDemo)
                    AnimatedOpacity(
                      opacity: _showVisualDemo ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Microphone button with pulse and glow
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ScaleTransition(
                                  scale: _micPulseAnimation,
                                  child: Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: _micGlowing
                                          ? const Color(0xFF2196F3)
                                          : const Color(0xFF9E9E9E),
                                      shape: BoxShape.circle,
                                      boxShadow: _micGlowing
                                          ? [
                                              BoxShadow(
                                                color: const Color(
                                                  0xFF2196F3,
                                                ).withOpacity(0.6),
                                                blurRadius: 20,
                                                spreadRadius: 5,
                                              ),
                                            ]
                                          : [],
                                    ),
                                    child: Icon(
                                      Icons.mic,
                                      size: 40,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                // Sound waves when glowing
                                if (_micGlowing)
                                  Positioned.fill(
                                    child: Center(
                                      child: Icon(
                                        Icons.graphic_eq,
                                        size: 50,
                                        color: Colors.blue.withOpacity(0.5),
                                      ),
                                    ),
                                  ),
                                // Animated hand
                                if (_showHand)
                                  Positioned(
                                    top: -30,
                                    right: -20,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, -1),
                                        end: Offset.zero,
                                      ).animate(_handController),
                                      child: const Text(
                                        '👆✨',
                                        style: TextStyle(fontSize: 32),
                                      ),
                                    ),
                                  ),
                                // Speech bubble "Sun!"
                                if (_showBubble)
                                  Positioned(
                                    top: -60,
                                    left: -80,
                                    child: ScaleTransition(
                                      scale: _bubbleController,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFF2196F3),
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.1,
                                              ),
                                              blurRadius: 8,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                        child: const Text(
                                          'Sun!',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF2196F3),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Instruction text
                            Text(
                              'Press and hold the mic\nto say the word!',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 14 : 16,
                                color: const Color(0xFF524643),
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

                  SizedBox(height: isSmallScreen ? 30 : 40),

                  // Start Practice Button
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<SpeechPracticeBloc>().add(
                        StartWordPracticeEvent(),
                      );
                    },
                    icon: const Icon(Icons.play_arrow, size: 26),
                    label: const Text(
                      'Start Practice',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8A65),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(240, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      elevation: 0,
                      shadowColor: Colors.black.withOpacity(0.3),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
