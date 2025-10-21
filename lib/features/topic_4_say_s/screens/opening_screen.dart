import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import '../bloc/say_s_bloc.dart';
import '../bloc/say_s_event.dart';
import '../models/say_s_models.dart';
import '../widgets/progress_circles_widget.dart';

class OpeningScreen extends StatefulWidget {
  const OpeningScreen({super.key});

  @override
  State<OpeningScreen> createState() => _OpeningScreenState();
}

class _OpeningScreenState extends State<OpeningScreen> {
  bool _canInteract = false;
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    // Play intro audio first, then enable buttons
    _playIntroAudioThenEnableButtons();
  }

  Future<void> _playIntroAudioThenEnableButtons() async {
    try {
      // Play opening intro audio
      await _audioPlayer.play(
        AssetSource('sounds/topic_4/lets_practice_the_s_sound.mp3'),
      );
      debugPrint('🔊 Playing opening intro audio');

      // Wait for audio to complete
      await _audioPlayer.onPlayerComplete.first;
      debugPrint('✅ Opening audio completed');

      // Add small buffer after audio, then enable buttons
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        setState(() {
          _canInteract = true;
        });
        debugPrint('✅ Buttons enabled');
      }
    } catch (e) {
      debugPrint('❌ Error playing intro audio: $e');
      // Enable buttons anyway after 5 seconds as fallback
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() {
            _canInteract = true;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;
    final isNarrowScreen = screenWidth < 400;

    // Responsive sizes
    final characterSize = isSmallScreen ? 40.0 : 50.0;
    final titleFontSize = isSmallScreen ? 24.0 : 28.0;
    final gifSize = isSmallScreen ? 180.0 : 220.0;
    final instructionFontSize = isSmallScreen ? 16.0 : 18.0;
    final tipFontSize = isSmallScreen ? 14.0 : 16.0;
    final buttonFontSize = isSmallScreen ? 16.0 : 18.0;

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/yellowBackGround.webp'),
          fit: BoxFit.cover,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isNarrowScreen ? 8 : 16,
                vertical: 4,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    color: const Color(0xFF524643),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isNarrowScreen ? 16 : 20,
                  vertical: isSmallScreen ? 8 : 12,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Character image and title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // AptY Character image
                        Container(
                          width: characterSize,
                          height: characterSize,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/apty_lens.webp',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        SizedBox(width: isSmallScreen ? 8 : 12),
                        Text(
                          'Say S!',
                          style: TextStyle(
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFB93A14),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),

                    // Circular GIF
                    Container(
                      width: gifSize,
                      height: gifSize,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 25,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.all(isSmallScreen ? 8 : 10),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/Sound_S.gif',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    // Instruction text
                    Text(
                      "Let's practice the S sound!",
                      style: TextStyle(
                        fontSize: instructionFontSize,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF524643),
                      ),
                    ),

                    // Progress stars
                    const ProgressCircles(
                      completedRounds: [false, false, false],
                      currentRound: 0, // Starting with round 1
                    ),

                    // Parent tip
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 16 : 20,
                        vertical: isSmallScreen ? 16 : 20,
                      ),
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
                        '👨‍👩‍👧 Practice saying "Sss" - no pressure!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: tipFontSize,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF524643),
                        ),
                      ),
                    ),

                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _canInteract
                                ? () {
                                    context.read<SaySBloc>().add(
                                      StartActivity(ActivityMode.practice),
                                    );
                                  }
                                : null,
                            icon: Icon(
                              Icons.play_arrow,
                              size: isSmallScreen ? 20 : 22,
                            ),
                            label: Text(
                              'Start',
                              style: TextStyle(
                                fontSize: buttonFontSize,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF8A65),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.grey[300],
                              disabledForegroundColor: Colors.grey[500],
                              padding: EdgeInsets.symmetric(
                                vertical: isSmallScreen ? 14 : 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),

                        SizedBox(width: isNarrowScreen ? 8 : 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _canInteract
                                ? () {
                                    context.read<SaySBloc>().add(
                                      StartActivity(ActivityMode.watch),
                                    );
                                  }
                                : null,
                            icon: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.remove_red_eye,
                                size: isSmallScreen ? 20 : 22,
                              ),
                            ),
                            label: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Text(
                                'Just Watch',
                                style: TextStyle(
                                  fontSize: buttonFontSize,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2196F3),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.grey[300],
                              disabledForegroundColor: Colors.grey[500],
                              padding: EdgeInsets.symmetric(
                                vertical: isSmallScreen ? 14 : 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isSmallScreen ? 16 : 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
