import 'package:flutter/material.dart';

class ParentTipBox extends StatefulWidget {
  final VoidCallback? onWhyPressed;

  const ParentTipBox({super.key, this.onWhyPressed});

  @override
  State<ParentTipBox> createState() => _ParentTipBoxState();
}

class _ParentTipBoxState extends State<ParentTipBox> {
  bool showInfo = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFf0f9ff),
            border: Border.all(color: const Color(0xFF3b82f6), width: 1.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Text('👨‍👩‍👧', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 6),
                  Text(
                    'Parent Tip:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1f2937),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildTipItem('🔇', 'Find a quiet spot'),
              _buildTipItem('💚', 'Encourage, don\'t correct'),
              _buildTipItem('🎯', 'Tech isn\'t perfect - that\'s OK!'),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () {
                  if (widget.onWhyPressed != null) {
                    // If callback is provided, use it (show dialog)
                    widget.onWhyPressed!();
                  } else {
                    // Otherwise, toggle inline info (old behavior)
                    setState(() {
                      showInfo = !showInfo;
                    });
                  }
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('ℹ️ Why?', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
        if (showInfo)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFe5e7eb)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ℹ️ About Voice Recognition',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1f2937),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'This uses voice tech that may struggle with accents, noise, or soft voices.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF4b5563)),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Results show what the APP heard, not your child\'s ability! 🎯',
                  style: TextStyle(fontSize: 12, color: Color(0xFF4b5563)),
                ),
                const SizedBox(height: 6),
                const Text(
                  'What matters: Your child is TRYING and PRACTICING! 💪',
                  style: TextStyle(fontSize: 12, color: Color(0xFF4b5563)),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        showInfo = false;
                      });
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Got it',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3b82f6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTipItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: Color(0xFF4b5563)),
            ),
          ),
        ],
      ),
    );
  }
}
