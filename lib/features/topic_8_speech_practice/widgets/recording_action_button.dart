import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RecordingActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isListening;
  final String? handSvgAsset;

  const RecordingActionButton({
    super.key,
    this.onPressed,
    required this.isListening,
    this.handSvgAsset,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFFB93A14); // Using the app's primary color
    final screenWidth = MediaQuery.of(context).size.width;

    final buttonSize = screenWidth * 0.2;
    final iconSize = buttonSize * 0.47;
    final endGlowRadius = buttonSize * 1.4;

    final handSize = buttonSize * 0.6;
    final handBottom = buttonSize * 0.7;
    final handRight = buttonSize * 0.62;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        GestureDetector(
          onTap: onPressed,
          child: Container(
            width: buttonSize,
            height: buttonSize,
            decoration: BoxDecoration(
              color: isListening ? Colors.red : themeColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  isListening ? Icons.mic : Icons.mic,
                  key: ValueKey(isListening),
                  color: Colors.white,
                  size: iconSize,
                ),
              ),
            ),
          ),
        ),
        if (handSvgAsset != null)
          Positioned(
            bottom: handBottom,
            right: handRight,
            child: SvgPicture.asset(handSvgAsset!, height: handSize),
          ),
      ],
    );
  }
}
