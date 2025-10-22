import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../bloc/speech_practice_bloc.dart';
import '../models/speech_practice_state.dart';

class StarsDisplay extends StatelessWidget {
  const StarsDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SpeechPracticeBloc>().state;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(state.stars.length, (index) {
        final starType = state.stars[index];
        final bool isAnimating =
            index == state.currentWordIndex &&
            (state.phase == GamePhase.result);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AnimatedScale(
            scale: isAnimating ? 1.3 : 1.0,
            duration: const Duration(milliseconds: 400),
            child: _buildStarWithGradient(starType),
          ),
        );
      }),
    );
  }

  Widget _buildStarWithGradient(StarType starType) {
    if (starType == StarType.empty) {
      return SvgPicture.asset(
        'assets/images/star_colorless.svg',
        width: 30,
        height: 30,
      );
    }

    // Create gradient based on star type
    Gradient gradient;
    switch (starType) {
      case StarType.gold:
        // Gold gradient (high confidence or word match)
        gradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFD700), // Gold
            Color(0xFFFFAA00), // Darker gold
          ],
        );
        break;
      case StarType.green:
        // Green gradient (starts with same letter)
        gradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4CAF50), // Green
            Color(0xFF388E3C), // Darker green
          ],
        );
        break;
      case StarType.blue:
        // Blue gradient (different word or no /s/ sound)
        gradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF42A5F5), // Blue
            Color(0xFF1976D2), // Darker blue
          ],
        );
        break;
      case StarType.red:
        // Red gradient (2 silence trials)
        gradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFEF5350), // Red
            Color(0xFFC62828), // Darker red
          ],
        );
        break;
      case StarType.empty:
        // Already handled above
        gradient = const LinearGradient(colors: [Colors.grey, Colors.grey]);
        break;
    }

    return ShaderMask(
      shaderCallback: (bounds) => gradient.createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: SvgPicture.asset(
        'assets/images/star_color.svg',
        width: 36, // Bigger than empty stars (30)
        height: 36,
      ),
    );
  }
}
