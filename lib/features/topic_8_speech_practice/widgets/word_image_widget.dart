import 'package:flutter/material.dart';

class WordImage extends StatelessWidget {
  final String emoji;
  final bool sparkle;

  const WordImage({super.key, required this.emoji, this.sparkle = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        color: const Color(0xFFf3f4f6),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: sparkle
                ? const Color(0xFFFFD700).withOpacity(0.6)
                : Colors.black.withOpacity(0.1),
            blurRadius: sparkle ? 20 : 10,
          ),
        ],
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 100))),
    );
  }
}
