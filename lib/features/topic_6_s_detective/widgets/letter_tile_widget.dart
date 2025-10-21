import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import '../models/letter_item.dart';

/// Simple shake curve: one quick shake that ends at rest
class ShakeCurve extends Curve {
  @override
  double transform(double t) {
    if (t == 1.0) return 1.0;
    return t;
  }
}

class LetterTileWidget extends StatefulWidget {
  final LetterItem letter;
  final VoidCallback onTap;
  final bool isHinted;

  const LetterTileWidget({
    super.key,
    required this.letter,
    required this.onTap,
    this.isHinted = false,
  });

  @override
  State<LetterTileWidget> createState() => _LetterTileWidgetState();
}

class _LetterTileWidgetState extends State<LetterTileWidget>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _circleController;
  late AnimationController _fillController;
  late AnimationController _wrongController;
  late AnimationController _hintController;
  late AnimationController _gradientController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _circleAnimation;
  late Animation<double> _fillAnimation;
  late Animation<double> _wrongShakeAnimation;
  late Animation<double> _wrongOpacityAnimation;
  late Animation<double> _hintPulseAnimation;

  bool _showCircle = false;
  bool _isWrongTap = false;
  bool _isFilled = false;
  bool _showSparkleBorder = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Gradient color pairs (avoiding yellow/gold)
  static const List<List<Color>> gradientPairs = [
    [Color(0xFFE91E63), Color(0xFF9C27B0)], // Pink to Purple
    [Color(0xFF9C27B0), Color(0xFF3F51B5)], // Purple to Indigo
    [Color(0xFF3F51B5), Color(0xFF2196F3)], // Indigo to Blue
    [Color(0xFF2196F3), Color(0xFF00BCD4)], // Blue to Cyan
    [Color(0xFF00BCD4), Color(0xFF009688)], // Cyan to Teal
    [Color(0xFF009688), Color(0xFF4CAF50)], // Teal to Green
    [Color(0xFF4CAF50), Color(0xFF66BB6A)], // Green to Light Green
    [Color(0xFFFF5722), Color(0xFFE91E63)], // Deep Orange to Pink
    [Color(0xFF7E57C2), Color(0xFFFF6B9D)], // Deep Purple to Light Pink
    [Color(0xFF26C6DA), Color(0xFF3F51B5)], // Light Cyan to Indigo
    [Color(0xFFFF6B9D), Color(0xFFFF5722)], // Light Pink to Orange
    [Color(0xFF66BB6A), Color(0xFF00BCD4)], // Light Green to Cyan
  ];

  List<Color> _getGradientColors() {
    final hash =
        widget.letter.letter.hashCode +
        widget.letter.row.hashCode +
        widget.letter.col.hashCode;
    return gradientPairs[hash.abs() % gradientPairs.length];
  }

  @override
  void initState() {
    super.initState();

    // Gradient animation controller
    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    // Scale controller for tap feedback
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _scaleController, curve: Curves.easeOut));

    // Circle pulse controller
    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _circleAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _circleController, curve: Curves.easeInOut),
    );

    // Fill controller for correct tap (radial from center)
    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fillAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fillController, curve: Curves.easeOut));

    // Wrong tap controller with single shake
    _wrongController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // Single shake animation: left -> right -> center
    _wrongShakeAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.0,
          end: -10.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: -10.0,
          end: 10.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 10.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 25,
      ),
    ]).animate(_wrongController);

    _wrongOpacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.6,
    ).animate(CurvedAnimation(parent: _wrongController, curve: Curves.easeOut));

    // Hint pulse controller
    _hintController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _hintPulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _hintController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _circleController.dispose();
    _fillController.dispose();
    _wrongController.dispose();
    _hintController.dispose();
    _gradientController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _handleTap() async {
    if (widget.letter.isFound) return;

    // Play audio immediately based on letter type
    if (widget.letter.isTargetLetter) {
      _playLetterCircleAudio();
    } else {
      _playOopsAudio();
    }

    if (widget.letter.isTargetLetter) {
      // Correct tap - show yellow circle animation
      setState(() {
        _showCircle = true;
      });

      // Initial scale
      await _scaleController.forward();

      // Circle pulse - complete this before calling onTap
      await _circleController.forward();
      await Future.delayed(const Duration(milliseconds: 150));
      await _circleController.reverse();

      // Show sparkle border circle and start golden fill animation
      setState(() {
        _isFilled = true;
        _showSparkleBorder = true;
      });
      await _fillController.forward();
      await Future.delayed(
        const Duration(milliseconds: 500),
      ); // Longer pause to see sparkles

      // Hide the sparkle border circle so only sparkles remain at border
      setState(() {
        _showSparkleBorder = false;
      });

      // Now call onTap after golden fill and sparkles are complete
      widget.onTap();
    } else {
      // Wrong tap - show grey circle and shake animation only
      setState(() {
        _showCircle = true;
        _isWrongTap = true;
      });

      // Initial scale
      await _scaleController.forward();

      // Shake animation
      await _wrongController.forward();
      await _wrongController.reverse();

      setState(() {
        _isWrongTap = false;
        _showCircle = false;
      });
      await _scaleController.reverse();

      // Now call onTap after shake animation is complete
      widget.onTap();
    }
  }

  Future<void> _playLetterCircleAudio() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/round/sss_short.mp3'));
    } catch (e) {
      print('Error playing letter circle audio: $e');
    }
  }

  Future<void> _playOopsAudio() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/oops.wav'));
    } catch (e) {
      print('Error playing oops audio: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = _getGradientColors();

    if (widget.letter.isFound) {
      return UnconstrainedBox(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Grey border circle
            Container(
              width: 85,
              height: 85,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey[400]!, width: 2),
              ),
            ),
            // Letter positioned freely
            Positioned.fill(
              child: Opacity(
                opacity: 0.2,
                child: ShaderMask(
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      colors: [Colors.grey[400]!, Colors.grey[300]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds);
                  },
                  child: Center(
                    child: CustomPaint(
                      size: const Size(140, 120),
                      painter: LetterPainter(
                        letter: widget.letter.letter,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: _handleTap,
      child: UnconstrainedBox(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Grey border circle
            Container(
              width: 85,
              height: 85,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.transparent),
              ),
            ),
            // Animated content
            Positioned.fill(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _scaleController,
                  _circleController,
                  _fillController,
                  _wrongController,
                  _gradientController,
                  if (widget.isHinted) _hintController,
                ]),
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Transform.translate(
                      offset: _isWrongTap
                          ? Offset(_wrongShakeAnimation.value, 0)
                          : Offset.zero,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          // Hint circle (golden, pulsing)
                          if (widget.isHinted)
                            Transform.scale(
                              scale: _hintPulseAnimation.value,
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFFFD700),
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                          // Circle outline
                          if (_showCircle && !widget.isHinted)
                            Transform.scale(
                              scale: _circleAnimation.value,
                              child: Opacity(
                                opacity: _circleAnimation.value > 1.0
                                    ? (1.5 - _circleAnimation.value) / 0.5
                                    : 1.0,
                                child: Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _isWrongTap
                                          ? Colors.transparent
                                          : const Color(0xFFFFD700),
                                      width: _isWrongTap ? 3 : 2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          // Thick yellow circle for sparkle border (appears during animation)
                          if (_showSparkleBorder)
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFFFD700),
                                  width: 1, // Thick border
                                ),
                              ),
                            ),
                          // Sparkles for correct tap - positioned above circle
                          if (_isFilled && _fillAnimation.value > 0.2)
                            //..._buildSparkles(),
                            // Radial golden fill from center
                            if (_isFilled)
                              ClipOval(
                                child: Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      center: Alignment.center,
                                      radius: 0.5,
                                      colors: [
                                        const Color(0xFFFFD700).withOpacity(
                                          0.4 * _fillAnimation.value,
                                        ),
                                        const Color(0xFFFFD700).withOpacity(
                                          0.2 * _fillAnimation.value,
                                        ),
                                        Colors.transparent,
                                      ],
                                      stops: [
                                        0.0,
                                        _fillAnimation.value * 0.7,
                                        _fillAnimation.value,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          // Letter with animated gradient
                          Opacity(
                            opacity: _isWrongTap
                                ? _wrongOpacityAnimation.value
                                : 1.0,
                            child: ShaderMask(
                              shaderCallback: (bounds) {
                                if (_isFilled) {
                                  // Golden fill effect for both correct and wrong letters
                                  return LinearGradient(
                                    colors: [
                                      Color.lerp(
                                        gradientColors[0],
                                        const Color(0xFFFFD700),
                                        _fillAnimation.value,
                                      )!,
                                      Color.lerp(
                                        gradientColors[1],
                                        const Color(0xFFFFD700),
                                        _fillAnimation.value,
                                      )!,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds);
                                }

                                final angle =
                                    _gradientController.value * 2 * math.pi;
                                return LinearGradient(
                                  colors: [
                                    gradientColors[0],
                                    gradientColors[1],
                                    gradientColors[0],
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                  begin: Alignment(
                                    math.cos(angle),
                                    math.sin(angle),
                                  ),
                                  end: Alignment(
                                    -math.cos(angle),
                                    -math.sin(angle),
                                  ),
                                ).createShader(bounds);
                              },
                              child: Center(
                                child: CustomPaint(
                                  size: const Size(140, 120),
                                  painter: LetterPainter(
                                    letter: widget.letter.letter,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LetterPainter extends CustomPainter {
  final String letter;
  final Color color;

  LetterPainter({required this.letter, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontSize: 55,
          fontWeight: FontWeight.bold,
          color: color,
          fontFamily: 'Arial',
          height: 1.3,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    // Center the text properly
    final offset = Offset(
      (size.width - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    );

    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is LetterPainter &&
        (oldDelegate.letter != letter || oldDelegate.color != color);
  }
}
