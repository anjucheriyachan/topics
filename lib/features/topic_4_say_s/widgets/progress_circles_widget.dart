import 'package:flutter/material.dart';

class ProgressCircles extends StatelessWidget {
  final List<bool> completedRounds;
  final bool showGlow;
  final int? animatingIndex; // Which star is currently animating
  final int currentRound; // Current round number (1-based)

  const ProgressCircles({
    super.key,
    required this.completedRounds,
    this.showGlow = false,
    this.animatingIndex,
    required this.currentRound,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isCompleted = completedRounds[index];
        final isAnimating = animatingIndex == index;
        final isCurrentRound = currentRound == index + 1; // Convert to 1-based

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 4,
          ), // Design spec: 4px padding
          child: AnimatedScale(
            scale: isAnimating ? 1.1 : (isCurrentRound ? 1.1 : 1.0),
            duration: const Duration(milliseconds: 400),
            child: _buildTrialCircle(isCompleted, index, isCurrentRound),
          ),
        );
      }),
    );
  }

  Widget _buildTrialCircle(bool isCompleted, int index, bool isCurrentRound) {
    // Determine colors and size based on state
    Color circleColor;
    Color borderColor;
    Color textColor;
    double circleSize;

    if (isCompleted) {
      // Completed: Green
      circleColor = const Color(0xFF4CAF50);
      borderColor = const Color(0xFF4CAF50);
      textColor = Colors.white;
      circleSize = 50;
    } else if (isCurrentRound) {
      // Current round: Orange and bigger
      circleColor = const Color(0xFFFF8A65); // Primary Orange
      borderColor = const Color(0xFFFF8A65);
      textColor = Colors.white;
      circleSize = 60; // Bigger size for current round
    } else {
      // Not started: Grey
      circleColor = Colors.grey.withOpacity(0.3);
      borderColor = Colors.grey.withOpacity(0.5);
      textColor = Colors.grey;
      circleSize = 50;
    }

    return Container(
      width: circleSize,
      height: circleSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: circleColor,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Center(
        child: Text(
          isCompleted
              ? '✓'
              : '${index + 1}', // Show tick when completed, number when not
          style: TextStyle(
            color: textColor,
            fontSize: isCurrentRound ? 28 : 24, // Bigger text for current round
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
