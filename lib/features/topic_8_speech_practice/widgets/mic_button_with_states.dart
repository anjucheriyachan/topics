import 'package:flutter/material.dart';
import 'dart:math' as math;

enum MicButtonState {
  ready, // Gray, pulsing
  pressed, // Blue, glowing
  recording, // Blue + timer ring
  processing, // Spinner
  soundDetected, // GREEN glow
  noSound, // RED pulse
  result, // Fades
}

class MicButtonWithStates extends StatefulWidget {
  final VoidCallback? onPressStart;
  final VoidCallback? onPressEnd;
  final MicButtonState state;
  final double recordingProgress; // 0.0 to 1.0 for timer ring

  const MicButtonWithStates({
    super.key,
    this.onPressStart,
    this.onPressEnd,
    required this.state,
    this.recordingProgress = 0.0,
  });

  @override
  State<MicButtonWithStates> createState() => _MicButtonWithStatesState();
}

class _MicButtonWithStatesState extends State<MicButtonWithStates>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();

    // Pulse animation (for ready and noSound states)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // Glow animation (for pressed and soundDetected states)
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    // Fade animation (for result state)
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      value: 1.0,
    );

    _updateAnimations();
  }

  @override
  void didUpdateWidget(MicButtonWithStates oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _updateAnimations();
    }
  }

  void _updateAnimations() {
    // Control which animations are running based on state
    switch (widget.state) {
      case MicButtonState.ready:
        _pulseController.repeat(reverse: true);
        _glowController.stop();
        _fadeController.value = 1.0;
        break;
      case MicButtonState.pressed:
        _pulseController.stop();
        _glowController.repeat(reverse: true);
        _fadeController.value = 1.0;
        break;
      case MicButtonState.recording:
        _pulseController.stop();
        _glowController.repeat(reverse: true);
        _fadeController.value = 1.0;
        break;
      case MicButtonState.processing:
        _pulseController.stop();
        _glowController.stop();
        _fadeController.value = 1.0;
        break;
      case MicButtonState.soundDetected:
        _pulseController.stop();
        _glowController.repeat(reverse: true);
        _fadeController.value = 1.0;
        break;
      case MicButtonState.noSound:
        _pulseController.repeat(reverse: true);
        _glowController.stop();
        _fadeController.value = 1.0;
        break;
      case MicButtonState.result:
        _pulseController.stop();
        _glowController.stop();
        _fadeController.animateTo(
          0.3,
          duration: const Duration(milliseconds: 500),
        );
        break;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _glowController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Color _getButtonColor() {
    switch (widget.state) {
      case MicButtonState.ready:
        return Colors.grey;
      case MicButtonState.pressed:
      case MicButtonState.recording:
        return Colors.blue;
      case MicButtonState.processing:
        return Colors.blue;
      case MicButtonState.soundDetected:
        return Colors.green;
      case MicButtonState.noSound:
        return Colors.red;
      case MicButtonState.result:
        return Colors.grey;
    }
  }

  Color _getGlowColor() {
    switch (widget.state) {
      case MicButtonState.pressed:
      case MicButtonState.recording:
        return Colors.blue;
      case MicButtonState.soundDetected:
        return Colors.green;
      case MicButtonState.noSound:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonSize = screenWidth * 0.2;
    final iconSize = buttonSize * 0.47;

    return GestureDetector(
      onTapDown: widget.onPressStart != null
          ? (_) => widget.onPressStart!()
          : null,
      onTapUp: widget.onPressEnd != null ? (_) => widget.onPressEnd!() : null,
      onTapCancel: widget.onPressEnd,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _pulseController,
          _glowController,
          _fadeController,
        ]),
        builder: (context, child) {
          return Opacity(
            opacity: _fadeController.value,
            child: SizedBox(
              width: buttonSize * 2.5,
              height: buttonSize * 2.5,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Glow rings (for pressed, recording, soundDetected, noSound)
                  if (widget.state == MicButtonState.pressed ||
                      widget.state == MicButtonState.recording ||
                      widget.state == MicButtonState.soundDetected)
                    ..._buildGlowRings(buttonSize),

                  // Pulse ring (for ready and noSound)
                  if (widget.state == MicButtonState.ready ||
                      widget.state == MicButtonState.noSound)
                    _buildPulseRing(buttonSize),

                  // Main button
                  Container(
                    width: buttonSize,
                    height: buttonSize,
                    decoration: BoxDecoration(
                      color: _getButtonColor(),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: widget.state == MicButtonState.processing
                          ? CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            )
                          : Icon(
                              Icons.mic,
                              color: Colors.white,
                              size: iconSize,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildGlowRings(double buttonSize) {
    final glowColor = _getGlowColor();
    final glowValue = _glowController.value;

    return [
      // Outer ring
      Container(
        width: buttonSize * (1.6 + glowValue * 0.4),
        height: buttonSize * (1.6 + glowValue * 0.4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: glowColor.withOpacity(0.3 - glowValue * 0.2),
            width: 3,
          ),
        ),
      ),
      // Middle ring
      Container(
        width: buttonSize * (1.3 + glowValue * 0.2),
        height: buttonSize * (1.3 + glowValue * 0.2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: glowColor.withOpacity(0.5 - glowValue * 0.3),
            width: 2,
          ),
        ),
      ),
    ];
  }

  Widget _buildPulseRing(double buttonSize) {
    final pulseValue = _pulseController.value;
    final color = widget.state == MicButtonState.noSound
        ? Colors.red
        : Colors.grey;

    return Container(
      width: buttonSize * (1.2 + pulseValue * 0.3),
      height: buttonSize * (1.2 + pulseValue * 0.3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withOpacity(0.4 - pulseValue * 0.2),
          width: 2,
        ),
      ),
    );
  }

  Widget _buildTimerRing(double buttonSize) {
    return CustomPaint(
      size: Size(buttonSize * 1.5, buttonSize * 1.5),
      painter: _TimerRingPainter(
        progress: widget.recordingProgress,
        color: Colors.blue,
      ),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _TimerRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background ring
    final bgPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress ring
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Start from top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
