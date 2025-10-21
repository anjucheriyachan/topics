import 'package:flutter/material.dart';

class AudioHint extends StatelessWidget {
  final String text;

  const AudioHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(color: Color(0xFFf9fafb)),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Color(0xFF6b7280)),
        textAlign: TextAlign.center,
      ),
    );
  }
}
