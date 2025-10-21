import 'package:flutter/material.dart';

class HintDialogWidget extends StatelessWidget {
  final VoidCallback onShowHint;
  final VoidCallback onKeepTrying;
  final Map<String, dynamic> chapterData;

  const HintDialogWidget({
    super.key,
    required this.onShowHint,
    required this.onKeepTrying,
    required this.chapterData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            // '💡'
            ' Need a hint?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB93A14),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: onShowHint,
            icon: const Icon(Icons.lightbulb, size: 22),
            label: const Text('Show Me One', style: TextStyle(fontSize: 18)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF8A65),
              foregroundColor: Colors.white,
              minimumSize: const Size(200, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: onKeepTrying,
            icon: const Icon(Icons.check, size: 24),
            label: const Text('Keep Trying', style: TextStyle(fontSize: 14)),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFFF8A65),
              side: const BorderSide(color: Color(0xFFFF8A65), width: 1),
              minimumSize: const Size(200, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
