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
          ),
          child: Center(child: _buildApTYFace()),
        );
      },
    );
  }

  Color _getShadowColor() {
    switch (widget.state) {
      case ApTYState.excited:
        return const Color(0xFFFFD700); // Gold
      case ApTYState.listening:
        return const Color(0xFF42A5F5); // Blue
      case ApTYState.concerned:
        return Colors.red;
      case ApTYState.encouraging:
        return const Color(0xFFFFC107); // Yellow
      case ApTYState.thinking:
        return Colors.orange;
      default:
        return const Color(0xFFB93A14);
    }
  }

  Widget _buildApTYFace() {
    switch (widget.state) {
      case ApTYState.neutral:
        return const Text('😊', style: TextStyle(fontSize: 30));
      case ApTYState.listening:
        return Transform.translate(
          offset: Offset(-3 * _animationController.value, 0),
          child: const Text('👂', style: TextStyle(fontSize: 30)),
        );
      case ApTYState.thinking:
        return const Text('🤔', style: TextStyle(fontSize: 30));
      case ApTYState.excited:
        return Transform.translate(
          offset: Offset(0, -5 * _animationController.value),
          child: const Text('🎉', style: TextStyle(fontSize: 30)),
        );
      case ApTYState.encouraging:
        return const Text('👍', style: TextStyle(fontSize: 30));
      case ApTYState.teaching:
        return const Text('👉', style: TextStyle(fontSize: 30));
      case ApTYState.concerned:
        return const Text('😟', style: TextStyle(fontSize: 30));
      case ApTYState.beckoning:
        return Transform.translate(
          offset: Offset(3 * _animationController.value, 0),
          child: const Text('💪', style: TextStyle(fontSize: 30)),
        );
      case ApTYState.headphones:
        return const Text('🎧', style: TextStyle(fontSize: 30));
    }
  }
}
