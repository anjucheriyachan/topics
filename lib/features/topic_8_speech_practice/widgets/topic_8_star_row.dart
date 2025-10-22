import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/speech_practice_state.dart';

/// Topic 8 specific star row with distinct animations for GOLD/GREEN/BLUE stars
class Topic8StarRow extends StatefulWidget {
  final int totalStars;
  final double size;
  final double spacing;
  final List<StarType> starTypes;

  const Topic8StarRow({
    super.key,
    this.totalStars = 3,
    this.size = 30,
    this.spacing = 4,
    required this.starTypes,
  });

  @override
  State<Topic8StarRow> createState() => _Topic8StarRowState();
}

class _Topic8StarRowState extends State<Topic8StarRow>
    with TickerProviderStateMixin {
  int _animatingStarIndex = -1;
  late List<AnimationController> _starControllers;
  late List<AnimationController> _glowControllers;
  late AudioPlayer _audioPlayer;
  StarType? _lastAnimatedStarType;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    // Create animation controllers for each star
    _starControllers = List.generate(
      widget.totalStars,
      (index) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 800), // Smoother fill animation
      ),
    );

    _glowControllers = List.generate(
      widget.totalStars,
      (index) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200), // Smoother glow pulse
      ),
    );
  }

  @override
  void didUpdateWidget(Topic8StarRow oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Check if a new star was just earned
    for (int i = 0; i < widget.starTypes.length; i++) {
      if (oldWidget.starTypes[i] == StarType.empty &&
          widget.starTypes[i] != StarType.empty) {
        // New star earned!
        _animateStar(i, widget.starTypes[i]);
        break;
      }
    }
  }

  Future<void> _animateStar(int index, StarType starType) async {
    if (_animatingStarIndex == index && _lastAnimatedStarType == starType) {
      return; // Already animating this star
    }

    if (!mounted) return; // Check if widget is still mounted

    setState(() {
      _animatingStarIndex = index;
      _lastAnimatedStarType = starType;
    });

    // Play appropriate audio based on star type
    _playStarAudio(starType);

    // Animate the star filling
    if (mounted && index < _starControllers.length) {
      await _starControllers[index].forward(from: 0);
    }

    if (!mounted) return; // Check again after await

    // Different glow animations based on star type
    switch (starType) {
      case StarType.gold:
        // GOLD: Strong sparkle and pulse (total: 800ms fill + 1500ms glow = 2300ms)
        if (mounted && index < _glowControllers.length) {
          _glowControllers[index].repeat(reverse: true);
          await Future.delayed(const Duration(milliseconds: 1500));
          if (mounted && index < _glowControllers.length) {
            _glowControllers[index].stop();
          }
        }
        break;

      case StarType.green:
        // GREEN: Gentle soft glow (total: 800ms fill + 1200ms glow = 2000ms)
        if (mounted && index < _glowControllers.length) {
          _glowControllers[index].repeat(reverse: true);
          await Future.delayed(const Duration(milliseconds: 1200));
          if (mounted && index < _glowControllers.length) {
            _glowControllers[index].stop();
          }
        }
        break;

      case StarType.blue:
        // BLUE: Subtle gentle animation (total: 800ms fill + 1000ms glow = 1800ms)
        if (mounted && index < _glowControllers.length) {
          _glowControllers[index].repeat(reverse: true);
          await Future.delayed(const Duration(milliseconds: 1000));
          if (mounted && index < _glowControllers.length) {
            _glowControllers[index].stop();
          }
        }
        break;

      case StarType.red:
        // RED: No animation - just fill instantly for silence trials
        break;

      case StarType.empty:
        break;
    }

    if (mounted) {
      setState(() {
        _animatingStarIndex = -1;
      });
    }
  }

  Future<void> _playStarAudio(StarType starType) async {
    try {
      // Stop any previous playback first
      await _audioPlayer.stop();
      await _audioPlayer.release();

      switch (starType) {
        case StarType.gold:
          // GOLD: Celebration chime
          await _audioPlayer.play(AssetSource('sounds/star_fill_ding.wav'));
          // Wait for audio to fully complete (star_fill_ding.wav duration)
          await Future.delayed(const Duration(milliseconds: 1000));
          break;

        case StarType.green:
        case StarType.blue:
          // GREEN/BLUE: Soft chime
          await _audioPlayer.play(AssetSource('sounds/star_fill_ding.wav'));
          // Wait for audio to fully complete
          await Future.delayed(const Duration(milliseconds: 1000));
          break;

        case StarType.red:
          // RED: Oops sound for no sound detected
          await _audioPlayer.play(AssetSource('sounds/oops.wav'));
          // Wait for audio to fully complete
          await Future.delayed(const Duration(milliseconds: 800));
          break;

        case StarType.empty:
          break;
      }
    } catch (e) {
      debugPrint('Error playing star audio: $e');
    }
  }

  @override
  void dispose() {
    // Stop all animations before disposing
    for (var controller in _starControllers) {
      if (controller.isAnimating) {
        controller.stop();
      }
      controller.dispose();
    }
    for (var controller in _glowControllers) {
      if (controller.isAnimating) {
        controller.stop();
      }
      controller.dispose();
    }
    // Stop audio and dispose
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.totalStars, (index) {
        final starType = index < widget.starTypes.length
            ? widget.starTypes[index]
            : StarType.empty;
        final isAnimating = _animatingStarIndex == index;

        // Give each star a fixed-width container to prevent shifting during animation
        return Container(
          width:
              widget.size *
              2.5, // Ample space for animation (size + glow + margin)
          alignment: Alignment.center,
          child: _buildStar(index, starType, isAnimating),
        );
      }),
    );
  }

  Widget _buildStar(int index, StarType starType, bool isAnimating) {
    // Empty star
    if (starType == StarType.empty) {
      return SvgPicture.asset(
        'assets/images/star_colorless.svg',
        width: widget.size,
        height: widget.size,
      );
    }

    // Filled star with animation
    return AnimatedBuilder(
      animation: Listenable.merge([
        _starControllers[index],
        _glowControllers[index],
      ]),
      builder: (context, child) {
        // Scale animation during filling
        final scale = isAnimating
            ? 1.0 + (_starControllers[index].value * 0.2)
            : 1.0 + (_glowControllers[index].value * 0.08);

        // Get colors based on star type
        final colors = _getStarColors(starType);

        // Build the star with effects
        return Stack(
          alignment: Alignment.center,
          children: [
            // Glow effect (for GOLD and GREEN)
            if ((starType == StarType.gold || starType == StarType.green) &&
                _glowControllers[index].isAnimating)
              Container(
                width: widget.size * 1.5,
                height: widget.size * 1.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: colors[0].withOpacity(
                        0.4 * _glowControllers[index].value,
                      ),
                      blurRadius: 15,
                      spreadRadius: 3,
                    ),
                  ],
                ),
              ),

            // The star itself
            Transform.scale(
              scale: scale,
              child: ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ).createShader(bounds),
                blendMode: BlendMode.srcIn,
                child: SvgPicture.asset(
                  'assets/images/star_color.svg',
                  width: widget.size,
                  height: widget.size,
                ),
              ),
            ),

            // Sparkles for GOLD stars
            if (starType == StarType.gold && isAnimating)
              Positioned.fill(
                child: CustomPaint(
                  painter: _SparklePainter(
                    progress: _starControllers[index].value,
                    color: colors[0],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  List<Color> _getStarColors(StarType starType) {
    switch (starType) {
      case StarType.gold:
        return [
          const Color(0xFFFFD700), // Gold
          const Color(0xFFFFAA00), // Darker gold
        ];
      case StarType.green:
        return [
          const Color(0xFF4CAF50), // Green
          const Color(0xFF388E3C), // Darker green
        ];
      case StarType.blue:
        return [
          const Color(0xFF42A5F5), // Blue
          const Color(0xFF1976D2), // Darker blue
        ];
      case StarType.red:
        return [
          const Color(0xFFEF5350), // Red
          const Color(0xFFC62828), // Darker red
        ];
      case StarType.empty:
        return [Colors.grey, Colors.grey];
    }
  }
}

/// Custom painter for sparkle effects on GOLD stars
class _SparklePainter extends CustomPainter {
  final double progress;
  final Color color;

  _SparklePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity((1.0 - progress) * 0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.5;

    // Draw sparkle lines (reduced from 8 to 6)
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60) * math.pi / 180;
      final startRadius = maxRadius * 0.4 * progress;
      final endRadius = maxRadius * progress;

      final start = Offset(
        center.dx + startRadius * math.cos(angle),
        center.dy + startRadius * math.sin(angle),
      );
      final end = Offset(
        center.dx + endRadius * math.cos(angle),
        center.dy + endRadius * math.sin(angle),
      );

      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) =>
      progress != oldDelegate.progress;
}
