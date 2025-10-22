import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/speech_practice_bloc.dart';
import '../models/speech_practice_state.dart';
import '../widgets/stars_display_widget.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SpeechPracticeBloc>().state;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

    // Safety check - don't render if we're beyond the star list
    if (state.currentWordIndex >= state.stars.length) {
      return const SizedBox.shrink();
    }

    final isGold = state.stars[state.currentWordIndex] == StarType.gold;

    return Column(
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
              Navigator.of(context).pop();
            },
          ),
        ),

        // Title with Apty image
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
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
            const SizedBox(width: 12),
            Text(
              'Say S Words! ',
              style: TextStyle(
                fontSize: isSmallScreen ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFB93A14),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Star display
        const StarsDisplay(),

        const SizedBox(height: 30),

        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Feedback text
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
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
                  child: Text(
                    state.feedbackText ?? '',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isGold
                          ? const Color(0xFF10b981)
                          : const Color(0xFFB93A14),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 30),

                // Word image with sparkle effect
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: isGold
                            ? const Color(0xFFFFD700).withOpacity(0.6)
                            : Colors.black.withOpacity(0.15),
                        blurRadius: isGold ? 25 : 20,
                        spreadRadius: isGold ? 5 : 3,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      state.currentWord.emoji,
                      style: const TextStyle(fontSize: 100),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
