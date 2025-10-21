import 'package:flutter/material.dart';

class SpeechCharacter extends StatelessWidget {
  final String emoji;
  final bool celebrating;

  const SpeechCharacter({
    super.key,
    required this.emoji,
    this.celebrating = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFfbbf24), Color(0xFFf97316)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 60))),
    );
  }
}
