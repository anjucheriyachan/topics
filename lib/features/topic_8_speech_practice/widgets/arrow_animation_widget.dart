import 'package:flutter/material.dart';

class ArrowAnimation extends StatefulWidget {
  final int delay;

  const ArrowAnimation({super.key, required this.delay});

  @override
  State<ArrowAnimation> createState() => _ArrowAnimationState();
}

class _ArrowAnimationState extends State<ArrowAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(10 * _controller.value, 0),
          child: const Icon(
            Icons.arrow_forward,
            size: 32,
            color: Color(0xFFa855f7),
          ),
        );
      },
    );
  }
}
