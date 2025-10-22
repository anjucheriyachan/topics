import 'package:flutter/material.dart';

enum ApTYState {
  neutral, // Smiling 😊
  listening, // Leaning, ear highlighted 👂
  thinking, // Processing 🤔
  excited, // Jumping, clapping 🎉
  encouraging, // Thumbs up 👍
  teaching, // Pointing 👉
  concerned, // Hand to ear 😟
  beckoning, // Come on gesture 💪
  headphones, // Listen Mode 🎧
}

class ApTYCircleWidget extends StatefulWidget {
  final ApTYState state;
  final double size;

  const ApTYCircleWidget({super.key, required this.state, this.size = 60});

  @override
  State<ApTYCircleWidget> createState() => _ApTYCircleWidgetState();
}

class _ApTYCircleWidgetState extends State<ApTYCircleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            // boxShadow: [
            //   BoxShadow(
            //     color: Colors.black.withOpacity(0.15),
            //     blurRadius: 8,
            //     spreadRadius: 1,
            //     offset: const Offset(0, 2),
            //   ),
            // ],
          ),
          child: Center(child: _buildApTYFace()),
        );
      },
    );
  }

  Widget _buildApTYFace() {
    final emojiSize = widget.size * 0.6; // Scale emoji to circle size

    switch (widget.state) {
      case ApTYState.neutral:
        // Show smiling emoji
        return Text('😊', style: TextStyle(fontSize: emojiSize));

      case ApTYState.listening:
        return Transform.translate(
          offset: Offset(-2 * _animationController.value, 0),
          child: Text('👂', style: TextStyle(fontSize: emojiSize)),
        );

      case ApTYState.thinking:
        return Text('🤔', style: TextStyle(fontSize: emojiSize));

      case ApTYState.excited:
        return Transform.translate(
          offset: Offset(0, -3 * _animationController.value),
          child: Text('🎉', style: TextStyle(fontSize: emojiSize)),
        );

      case ApTYState.encouraging:
        return Text('👍', style: TextStyle(fontSize: emojiSize));

      case ApTYState.teaching:
        return Text('👉', style: TextStyle(fontSize: emojiSize));

      case ApTYState.concerned:
        return Text('😟', style: TextStyle(fontSize: emojiSize));

      case ApTYState.beckoning:
        return Transform.translate(
          offset: Offset(2 * _animationController.value, 0),
          child: Text('💪', style: TextStyle(fontSize: emojiSize)),
        );

      case ApTYState.headphones:
        return Text('🎧', style: TextStyle(fontSize: emojiSize));
    }
  }
}
