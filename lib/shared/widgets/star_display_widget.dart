/*
import 'package:flutter/material.dart';

class StarDisplayWidget extends StatefulWidget {
  final int foundCount;
  final int totalStars;

  const StarDisplayWidget({
    Key? key,
    required this.foundCount,
    this.totalStars = 6,
  }) : super(key: key);

  @override
  State<StarDisplayWidget> createState() => _StarDisplayWidgetState();
}

class _StarDisplayWidgetState extends State<StarDisplayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  int _lastFoundCount = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _lastFoundCount = widget.foundCount;
  }

  @override
  void didUpdateWidget(StarDisplayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.foundCount > _lastFoundCount) {
      _pulseController.forward(from: 0);
      _lastFoundCount = widget.foundCount;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.totalStars, (index) {
        final isFilled = index < widget.foundCount;
        final isJustFilled = index == widget.foundCount - 1;

        return AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final scale = isJustFilled
                ? 1.0 + (_pulseController.value * 0.2)
                : 1.0;
            return Transform.scale(
              scale: scale,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Icon(
                  isFilled ? Icons.star : Icons.star_border,
                  color: isFilled ? const Color(0xFFFFD700) : Colors.grey[400],
                  size: 32,
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
*/
