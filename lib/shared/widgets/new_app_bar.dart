// Global Lesson Appbar Components
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

class GlobalLessonState {
  static String lessonName = 'Lesson 1';
  static String topicName = 'Topic';
  static String? firstTopicId;
  static String? currentTopicId;

  static final ValueNotifier<String> topicNameVN = ValueNotifier<String>(
    'Topic',
  );

  static void setTopic({required String? id, required String name}) {
    currentTopicId = id;
    topicName = name;
    topicNameVN.value = name;
  }
}

Widget lessonAppbarGlobal({
  required VoidCallback onBack,
  int? starsEarned,
  int? starTotal,
  Color? color = Colors.black,
  bool showTopicNameCenter = false,
  bool showSkip = true,
  final VoidCallback? onSkip,
  bool showTopicList = true,
  String topicName = '',
  String title = '',
}) {
  const EdgeInsets kSkipPadding = EdgeInsets.symmetric(horizontal: 8.0);

  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const SizedBox(height: 20),
      SizedBox(
        height: 56,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Left: Back
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: onBack,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(Icons.arrow_back_ios, color: color, size: 24),
                ),
              ),
            ),

            // Center: Stars

            // Right: Skip
            if (showSkip)
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: onSkip,
                  child: Padding(
                    padding: kSkipPadding,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),

      if (title.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(20.0, 10, 20, 20),
          child: Align(
            alignment: Alignment.topCenter,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB93A14),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      if (starsEarned != null && starTotal != null && starTotal != 0)
        SimpleStarRow(
          foundCount: starsEarned,
          totalStars: starTotal,
          size: 24,
          spacing: 4,
        ),
    ],
  );
}

// Simple star row with Lottie animation overlay when star is awarded
class SimpleStarRow extends StatefulWidget {
  final int foundCount;
  final int totalStars;
  final double size;
  final double spacing;
  final List<dynamic>?
  starTypes; // Optional: List of StarType for colored stars

  const SimpleStarRow({
    super.key,
    required this.foundCount,
    this.totalStars = 6,
    this.size = 20,
    this.spacing = 2,
    this.starTypes,
  });

  @override
  State<SimpleStarRow> createState() => _SimpleStarRowState();
}

class _SimpleStarRowState extends State<SimpleStarRow> {
  int _displayedCount = 0;
  int _animatingStarIndex = -1;
  Timer? _delayTimer;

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
      _delayTimer?.cancel();

      // Check if the new star is a GOLD star (not green)
      final newStarIndex = oldWidget.foundCount;
      final isGoldStar =
          widget.starTypes ==
              null || // If no starTypes provided, show animation for all
          (newStarIndex < widget.starTypes!.length &&
              widget.starTypes![newStarIndex].toString().contains('gold'));

      // Show Lottie animation for GOLD stars or all stars if starTypes is null
      if (isGoldStar) {
        // Set the animating star index immediately
        if (mounted) {
          setState(() {
            _animatingStarIndex = newStarIndex;
            _displayedCount = widget.foundCount;
          });
        }

        // Clear the animation after Lottie completes
        _delayTimer = Timer(const Duration(milliseconds: 1500), () {
          if (mounted) {
            setState(() {
              _animatingStarIndex = -1;
            });
          }
        });
      } else {
        // For GREEN stars, just update the count immediately without animation
        if (mounted) {
          setState(() {
            _displayedCount = widget.foundCount;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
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

            // Determine star type
            Widget starWidget;
            if (!isFilled) {
              // Empty star - use SVG
              starWidget = SvgPicture.asset(
                'assets/images/star_colorless.svg',
                width: widget.size,
                height: widget.size,
                fit: BoxFit.contain,
              );
            } else if (widget.starTypes != null &&
                index < widget.starTypes!.length) {
              // Check star type
              final starType = widget.starTypes![index].toString();
              if (starType.contains('green')) {
                // Green star with gradient - bigger size
                starWidget = ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF7ED321), // Green
                      Color(0xFF5FB300), // Darker green
                    ],
                  ).createShader(bounds),
                  blendMode: BlendMode.srcIn,
                  child: SvgPicture.asset(
                    'assets/images/star_color.svg',
                    width: widget.size * 1.2, // 20% bigger
                    height: widget.size * 1.2,
                    fit: BoxFit.contain,
                  ),
                );
              } else {
                // Gold star with gradient - bigger size
                starWidget = ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFD700), // Gold
                      Color(0xFFFFAA00), // Darker gold
                    ],
                  ).createShader(bounds),
                  blendMode: BlendMode.srcIn,
                  child: SvgPicture.asset(
                    'assets/images/star_color.svg',
                    width: widget.size * 1.2, // 20% bigger
                    height: widget.size * 1.2,
                    fit: BoxFit.contain,
                  ),
                );
              }
            } else {
              // Default gold star with gradient - bigger size
              starWidget = ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFD700), // Gold
                    Color(0xFFFFAA00), // Darker gold
                  ],
                ).createShader(bounds),
                blendMode: BlendMode.srcIn,
                child: SvgPicture.asset(
                  'assets/images/star_color.svg',
                  width: widget.size * 1.2, // 20% bigger
                  height: widget.size * 1.2,
                  fit: BoxFit.contain,
                ),
              );
            }

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: widget.spacing),
              child: starWidget,
            );
          }),
        ),

        // Lottie animation overlay on the specific star being filled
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

// Updated StarsRowSvg for lessonAppbarGlobal (unchanged)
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
              ? ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFD700), // Gold
                      Color(0xFFFFAA00), // Darker gold
                    ],
                  ).createShader(bounds),
                  blendMode: BlendMode.srcIn,
                  child: SvgPicture.asset(
                    'assets/images/star_color.svg',
                    width: _size * 1.2, // 20% bigger than empty stars
                    height: _size * 1.2,
                    fit: BoxFit.contain,
                  ),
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

// Updated StarDisplayWidget with 2-second delay animation (unchanged)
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
  Timer? _delayTimer;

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

      // Cancel any existing timer
      _delayTimer?.cancel();

      // Start 2-second delay before filling the star
      _delayTimer = Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() {
          _displayedCount = widget.foundCount;
        });
        _pulseController.forward(from: 0);
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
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
                    ? ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFFFD700), // Gold
                            Color(0xFFFFAA00), // Darker gold
                          ],
                        ).createShader(bounds),
                        blendMode: BlendMode.srcIn,
                        child: SvgPicture.asset(
                          'assets/images/star_color.svg',
                          width: 38, // Bigger than empty stars (32)
                          height: 38,
                          fit: BoxFit.contain,
                        ),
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
