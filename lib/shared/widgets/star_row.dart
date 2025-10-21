import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'dart:async';

// Updated StarsRowSvg for lessonAppbarGlobal
class StarsRowSvg extends StatelessWidget {
  final int stars;
  final int maxStars;

  static const double _size = 32;
  static const double _spacing = 8;

  const StarsRowSvg({super.key, required this.stars, required this.maxStars})
    : assert(maxStars > 0, 'maxStars must be > 0');

  @override
  Widget build(BuildContext context) {
    final int clamped = stars.clamp(0, maxStars).toInt();

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      children: List.generate(maxStars, (i) {
        final bool isFilled = i < clamped;
        return Padding(
          padding: EdgeInsets.only(right: i == maxStars - 1 ? 0 : _spacing),
          child: isFilled
              ? Image.asset(
                  'assets/images/star_color.webp',
                  width: _size,
                  height: _size,
                  fit: BoxFit.contain,
                )
              : SvgPicture.asset(
                  'assets/images/star_colorless.svg',
                  width: _size,
                  height: _size,
                  fit: BoxFit.contain,
                ),
        );
      }),
    );
  }
}

// Updated StarDisplayWidget - immediate update with animation
class StarDisplayWidget extends StatefulWidget {
  final int foundCount;
  final int totalStars;

  const StarDisplayWidget({
    super.key,
    required this.foundCount,
    this.totalStars = 6,
  });

  @override
  State<StarDisplayWidget> createState() => _StarDisplayWidgetState();
}

class _StarDisplayWidgetState extends State<StarDisplayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  int _lastFoundCount = 0;
  int _displayedCount = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _lastFoundCount = widget.foundCount;
    _displayedCount = widget.foundCount;
  }

  @override
  void didUpdateWidget(StarDisplayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.foundCount > _lastFoundCount) {
      _lastFoundCount = widget.foundCount;

      // Update immediately - no delay
      setState(() {
        _displayedCount = widget.foundCount;
      });
      _pulseController.forward(from: 0);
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
        final isFilled = index < _displayedCount;
        final isJustFilled = index == _displayedCount - 1;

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
                child: isFilled
                    ? Image.asset(
                        'assets/images/star_color.webp',
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                      )
                    : SvgPicture.asset(
                        'assets/images/star_colorless.svg',
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                      ),
              ),
            );
          },
        );
      }),
    );
  }
}

// Simple star row - immediate update (for inline use in SDetectiveScreen)
class SimpleStarRow extends StatefulWidget {
  final int foundCount;
  final int totalStars;
  final double size;
  final double spacing;

  const SimpleStarRow({
    super.key,
    required this.foundCount,
    this.totalStars = 6,
    this.size = 20,
    this.spacing = 2,
  });

  @override
  State<SimpleStarRow> createState() => _SimpleStarRowState();
}

class _SimpleStarRowState extends State<SimpleStarRow> {
  int _displayedCount = 0;
  int _animatingStarIndex = -1;
  Timer? _animationTimer;

  @override
  void initState() {
    super.initState();
    _displayedCount = widget.foundCount;
  }

  @override
  void didUpdateWidget(SimpleStarRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.foundCount > oldWidget.foundCount) {
      // Cancel any existing timer
      _animationTimer?.cancel();

      final newStarIndex = oldWidget.foundCount;

      // Set the animating star index
      if (mounted) {
        setState(() {
          _animatingStarIndex = newStarIndex;
          _displayedCount = widget.foundCount;
        });
      }

      // Clear the animation after Lottie completes
      _animationTimer = Timer(const Duration(milliseconds: 800), () {
        if (mounted) {
          setState(() {
            _animatingStarIndex = -1;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // Star row
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(widget.totalStars, (index) {
            final isFilled = index < _displayedCount;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: widget.spacing),
              child: isFilled
                  ? SvgPicture.asset(
                      'assets/images/star_color.svg',
                      width: widget.size,
                      height: widget.size,
                      fit: BoxFit.contain,
                    )
                  : SvgPicture.asset(
                      'assets/images/star_colorless.svg',
                      width: widget.size,
                      height: widget.size,
                      fit: BoxFit.contain,
                    ),
            );
          }),
        ),

        // Lottie animation overlay for the animating star
        if (_animatingStarIndex >= 0)
          Positioned(
            left: _calculateStarPosition(_animatingStarIndex),
            child: RepaintBoundary(
              child: SizedBox(
                width: widget.size * 3, // Make Lottie 3x larger for emphasis
                height: widget.size * 3,
                child: Lottie.asset(
                  'assets/images/star.json',
                  repeat: false,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // Calculate the position of a specific star
  double _calculateStarPosition(int index) {
    // Each star takes up: size + 2*spacing
    final starWidth = widget.size + (widget.spacing * 2);

    // Calculate position from left edge
    final starCenterPosition = (index * starWidth) + (widget.size / 2);

    // Offset to center the Lottie animation (which is 3x the star size)
    final lottieOffset = (widget.size * 3) / 2;

    return starCenterPosition - lottieOffset;
  }
}
