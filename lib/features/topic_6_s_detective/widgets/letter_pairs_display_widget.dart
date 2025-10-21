import 'package:flutter/material.dart';

class LetterPairsDisplayWidget extends StatelessWidget {
  final int completedPairs;
  final List<String> foundCapitalS;
  final List<String> foundLowercaseS;

  const LetterPairsDisplayWidget({
    super.key,
    required this.completedPairs,
    required this.foundCapitalS,
    required this.foundLowercaseS,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (index) {
          final isCapitalFound = index < foundCapitalS.length;
          final isLowercaseFound = index < foundLowercaseS.length;
          final isPairComplete = isCapitalFound && isLowercaseFound;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Capital S
                _buildLetterBox('S', isCapitalFound, isPairComplete),
                const SizedBox(width: 4),
                // Lowercase s
                _buildLetterBox('s', isLowercaseFound, isPairComplete),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLetterBox(String letter, bool isFound, bool isPairComplete) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isFound
            ? (isPairComplete
                  ? const Color(0xFFFFD700).withOpacity(0.3)
                  : Colors.white.withOpacity(0.5))
            : Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isFound
              ? (isPairComplete
                    ? const Color(0xFFFFD700)
                    : const Color(0xFFFF8A65))
              : Colors.grey.withOpacity(0.3),
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: isFound ? 1.0 : 0.3,
        child: Text(
          letter,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isFound
                ? (isPairComplete
                      ? const Color(0xFFFFD700)
                      : const Color(0xFFFF8A65))
                : Colors.grey,
          ),
        ),
      ),
    );
  }
}
