import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/speech_practice_bloc.dart';
import '../widgets/stars_display_widget.dart';
import '../widgets/recording_action_button.dart';

class ProcessingScreen extends StatelessWidget {
  const ProcessingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SpeechPracticeBloc>().state;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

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
                // Word image
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 20,
                        spreadRadius: 3,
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

                const SizedBox(height: 40),

                // Recording button
                const RecordingActionButton(isListening: false),

                const SizedBox(height: 16),

                const Text(
                  'Sound detected!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF10b981),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 24),

                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB93A14)),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Checking...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF524643),
                    fontWeight: FontWeight.w600,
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
