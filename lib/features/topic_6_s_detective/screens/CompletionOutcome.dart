import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:lottie/lottie.dart';

enum CompletionOutcome { success, ok, fail }

enum BubbleTailSide { left, right }

class APTYResponseOverlay extends StatefulWidget {
  const APTYResponseOverlay({
    super.key,
    required this.outcome,
    required this.text,
    this.textColor = Colors.red,
    this.visible = true,
    this.onFinished,
    this.playAudio = false,
    this.audioUrl,
    this.showStars = true,
  });

  final CompletionOutcome outcome;
  final String text;
  final bool visible;
  final Color textColor;
  final VoidCallback? onFinished;
  final bool showStars;
  final bool playAudio;
  final String? audioUrl;

  @override
  State<APTYResponseOverlay> createState() => _APTYResponseOverlayState();
}

class _APTYResponseOverlayState extends State<APTYResponseOverlay>
    with TickerProviderStateMixin {
  bool _show = false;

  // ⭐ Stars - zoom out animation only (starts at 1.0, ends at 0.0)
  late final AnimationController _starZoomCtrl;
  bool _showStars = false;

  static const double _starSize = 120;
  static const double _topOffset = 8;

  Timer? _hideTimer;

  // 🔊 Audio
  late final AudioPlayer _player;
  bool _playedAudioForCycle = false;

  static const List<String> _successAudios = <String>[
    'assets/audio/success_1.mp3',
    'assets/audio/success_2.mp3',
    'assets/audio/success_3.mp3',
  ];
  static const List<String> _okAudios = <String>[
    'assets/audio/ok_1.mp3',
    'assets/audio/ok_2.mp3',
    'assets/audio/ok_3.mp3',
  ];
  static const List<String> _failAudios = <String>[
    'assets/audio/fail_1.mp3',
    'assets/audio/fail_2.mp3',
    'assets/audio/fail_3.mp3',
  ];

  // Asset paths - replace with your actual asset paths
  static const String _aptyHappy = 'assets/images/happy.webp';
  static const String _aptyNormal = 'assets/images/normal.webp';
  static const String _aptySad = 'assets/images/sad.webp';
  static const String _starsSuccess = 'assets/images/star.json';
  // static const String _congratulation = 'assets/images/congratulation.json'; // Unused for now

  @override
  void initState() {
    super.initState();
    _show = widget.visible;
    _player = AudioPlayer();

    // Zoom out animation: starts at 1.0 (full size) and animates to 0.0
    _starZoomCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
      value: 1.0, // Start at full size
    );

    // Show immediately if visible
    if (widget.visible) {
      _maybeStartStars();
      _maybePlayAudio();
      _armAutoHide();
    }
  }

  @override
  void didUpdateWidget(covariant APTYResponseOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);

    final justBecameVisible = !oldWidget.visible && widget.visible;
    final outcomeChanged = oldWidget.outcome != widget.outcome;
    final starsToggled = oldWidget.showStars != widget.showStars;

    if (oldWidget.visible != widget.visible) {
      setState(() => _show = widget.visible);
      if (widget.visible) _playedAudioForCycle = false;
      _armAutoHide();
    }

    if ((justBecameVisible || outcomeChanged || starsToggled) &&
        widget.visible) {
      _maybeStartStars();
      _maybePlayAudio();
    }
  }

  void _armAutoHide() {
    _hideTimer?.cancel();
    if (!_show) return;
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _show = false);
      widget.onFinished?.call();
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _starZoomCtrl.dispose();
    _player.dispose();
    super.dispose();
  }

  void _maybeStartStars() {
    final shouldShowStarAnim =
        widget.visible &&
        widget.showStars &&
        (widget.outcome == CompletionOutcome.success ||
            widget.outcome == CompletionOutcome.ok);

    if (!shouldShowStarAnim) {
      _showStars = false;
      _starZoomCtrl.value = 1.0; // Reset to full size
      return;
    }

    setState(() => _showStars = true);
    _starZoomCtrl.value = 1.0; // Start at full size

    // Zoom out from 1.0 to 0.0
    _starZoomCtrl.reverse(from: 1.0).whenComplete(() {
      if (!mounted) return;
      setState(() => _showStars = false);
    });
  }

  Future<void> _maybePlayAudio() async {
    if (!widget.playAudio || !widget.visible || _playedAudioForCycle) return;

    try {
      final String? explicit = (widget.audioUrl?.trim().isEmpty ?? true)
          ? null
          : widget.audioUrl!.trim();
      String? pick = explicit ?? _pickDefaultFor(widget.outcome);

      if (pick.isEmpty) return;

      await _player.stop();
      await _player.play(AssetSource(pick));

      _playedAudioForCycle = true;
    } catch (_) {
      // ignore
    }
  }

  String _pickDefaultFor(CompletionOutcome o) {
    final list = switch (o) {
      CompletionOutcome.success => _successAudios,
      CompletionOutcome.ok => _okAudios,
      CompletionOutcome.fail => _failAudios,
    };
    if (list.isEmpty) return '';
    return list[DateTime.now().millisecondsSinceEpoch % list.length];
  }

  @override
  Widget build(BuildContext context) {
    // Show immediately - no animation delay
    if (!_show) return const SizedBox.shrink();

    final textColor = widget.outcome == CompletionOutcome.fail
        ? Colors.red
        : Colors.green;

    final textStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: textColor,
      fontWeight: FontWeight.w800,
      fontSize: 28,
    );

    final aptyAsset = _assetFor(widget.outcome);

    // final bool showCelebrationBg =
    //     widget.visible &&
    //     (widget.outcome == CompletionOutcome.success ||
    //         widget.outcome == CompletionOutcome.ok);

    // Bubble variants with emoji
    final bubble = _SpeechBubble(
      background: Colors.white,
      tailSide: BubbleTailSide.right,
      elevation: 2,
      radius: 14,
      tailWidth: 12,
      tailHeight: 10,
      tailOffsetFromBottom: 33,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300, minWidth: 200),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(widget.text, style: textStyle),
        ),
      ),
    );

    final bubble2 = _SpeechBubble(
      background: Colors.white,
      tailSide: BubbleTailSide.left,
      elevation: 2,
      radius: 14,
      tailWidth: 12,
      tailHeight: 10,
      tailOffsetFromBottom: 33,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300, minWidth: 200),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            widget.text,
            style: textStyle,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );

    Widget outcomeLayer;
    switch (widget.outcome) {
      case CompletionOutcome.success:
        outcomeLayer = Positioned(
          left: 16,
          right: 16,
          bottom: 60,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.only(right: 160),
                  child: bubble,
                ),
              ),
              Positioned(
                right: -20,
                bottom: -80,
                child: Transform.rotate(
                  angle: -math.pi / 20,
                  alignment: Alignment.bottomRight,
                  child: Image.asset(
                    aptyAsset,
                    width: 200,
                    height: 300,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        );
        break;

      case CompletionOutcome.ok:
        outcomeLayer = Positioned(
          left: 16,
          right: 16,
          bottom: 40,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(right: 160),
                  child: bubble,
                ),
              ),
              Positioned(
                right: -40,
                bottom: -80,
                child: Transform.rotate(
                  angle: -math.pi / 25,
                  alignment: Alignment.bottomRight,
                  child: Image.asset(
                    aptyAsset,
                    width: 200,
                    height: 300,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        );
        break;

      case CompletionOutcome.fail:
        outcomeLayer = Positioned(
          left: 16,
          right: 4,
          bottom: 40,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.only(left: 160),
                  child: bubble2,
                ),
              ),
              Positioned(
                left: 15,
                bottom: -100,
                child: Transform.rotate(
                  angle: -math.pi / 25,
                  alignment: Alignment.bottomLeft,
                  child: Image.asset(
                    aptyAsset,
                    width: 220,
                    height: 300,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        );
        break;
    }

    // ⭐ Stars layer - starts at full size and zooms out
    final starsLayer = (_showStars && widget.showStars)
        ? AnimatedBuilder(
            animation: _starZoomCtrl,
            builder: (context, _) {
              final size = MediaQuery.of(context).size;

              // Position at top center
              final left = (size.width - _starSize) / 2;
              final top = _topOffset;

              // Zoom out: 1.0 (full size) -> 0.0 (invisible)
              final scale = Curves.easeInOut.transform(_starZoomCtrl.value);
              final opacity = scale.clamp(0.0, 1.0);

              return Positioned(
                left: left,
                top: top,
                width: _starSize,
                height: _starSize,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment.center,
                      child: Lottie.asset(
                        _starsSuccess,
                        repeat: true,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              );
            },
          )
        : const SizedBox.shrink();

    // 🎉 Celebration background - SHOWS IMMEDIATELY
    // Commented out as not currently used in the Stack
    // final celebrationBg = showCelebrationBg
    //     ? Positioned.fill(
    //         child: IgnorePointer(
    //           child: Lottie.asset(
    //             _congratulation,
    //             repeat: false,
    //             fit: BoxFit.cover,
    //           ),
    //         ),
    //       )
    //     : const SizedBox.shrink();

    return IgnorePointer(
      ignoring: true,
      child: SizedBox.expand(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            //celebrationBg,
            outcomeLayer,
            starsLayer,
          ],
        ),
      ),
    );
  }

  String _assetFor(CompletionOutcome o) {
    switch (o) {
      case CompletionOutcome.success:
        return _aptyHappy;
      case CompletionOutcome.ok:
        return _aptyNormal;
      case CompletionOutcome.fail:
        return _aptySad;
    }
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({
    required this.child,
    required this.background,
    required this.tailSide,
    required this.elevation,
    required this.radius,
    required this.tailWidth,
    required this.tailHeight,
    required this.tailOffsetFromBottom,
  });

  final Widget child;
  final Color background;
  final BubbleTailSide tailSide;
  final double elevation;
  final double radius;
  final double tailWidth;
  final double tailHeight;
  final double tailOffsetFromBottom;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BubblePainter(
        color: background,
        tailSide: tailSide,
        elevation: elevation,
        radius: radius,
        tailWidth: tailWidth,
        tailHeight: tailHeight,
        tailOffsetFromBottom: tailOffsetFromBottom,
      ),
      child: child,
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({
    required this.color,
    required this.tailSide,
    required this.elevation,
    required this.radius,
    required this.tailWidth,
    required this.tailHeight,
    required this.tailOffsetFromBottom,
    Color? borderColor,
    double? borderWidth,
  }) : borderColor = borderColor ?? Colors.amber.withOpacity(0.6),
       borderWidth = borderWidth ?? 1.0;

  final Color color;
  final BubbleTailSide tailSide;
  final double elevation;
  final double radius;
  final double tailWidth;
  final double tailHeight;
  final double tailOffsetFromBottom;
  final Color borderColor;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final leftInset = tailSide == BubbleTailSide.left ? tailWidth : 0.0;
    final rightInset = tailSide == BubbleTailSide.right ? tailWidth : 0.0;

    final bubbleRect = Rect.fromLTWH(
      leftInset,
      0,
      size.width - leftInset - rightInset,
      size.height,
    );
    final rrect = RRect.fromRectAndRadius(bubbleRect, Radius.circular(radius));

    if (elevation > 0) {
      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawRRect(rrect, shadowPaint);
    }

    final fill = Paint()..color = color;
    canvas.drawRRect(rrect, fill);

    final tailPath = Path();
    if (tailSide == BubbleTailSide.right) {
      final baseX = bubbleRect.right;
      final baseY = (bubbleRect.bottom - tailOffsetFromBottom).clamp(
        bubbleRect.top + 4,
        bubbleRect.bottom - 4,
      );
      tailPath
        ..moveTo(baseX, baseY - tailHeight / 2)
        ..lineTo(baseX + tailWidth, baseY)
        ..lineTo(baseX, baseY + tailHeight / 2)
        ..close();
    } else {
      final baseX = bubbleRect.left;
      final baseY = (bubbleRect.bottom - tailOffsetFromBottom).clamp(
        bubbleRect.top + 4,
        bubbleRect.bottom - 4,
      );
      tailPath
        ..moveTo(baseX, baseY - tailHeight / 2)
        ..lineTo(baseX - tailWidth, baseY)
        ..lineTo(baseX, baseY + tailHeight / 2)
        ..close();
    }
    canvas.drawPath(tailPath, fill);

    final outline = Path()
      ..addRRect(rrect)
      ..addPath(tailPath, Offset.zero);

    final double fadeW = (tailWidth + radius).clamp(16.0, 56.0);
    final Rect bounds = Rect.fromLTRB(
      bubbleRect.left - (tailSide == BubbleTailSide.left ? tailWidth : 0.0),
      bubbleRect.top,
      bubbleRect.right + (tailSide == BubbleTailSide.right ? tailWidth : 0.0),
      bubbleRect.bottom,
    );

    final bool tailOnRight = tailSide == BubbleTailSide.right;
    final double stopOpaque = (bounds.width - fadeW) / bounds.width;
    final double stopTransparent = 1.0;

    final gradient = LinearGradient(
      begin: tailOnRight ? Alignment.centerLeft : Alignment.centerRight,
      end: tailOnRight ? Alignment.centerRight : Alignment.centerLeft,
      colors: <Color>[
        borderColor,
        borderColor.withOpacity(0.1),
        borderColor.withOpacity(0.13),
        borderColor.withOpacity(0.0),
      ],
      stops: <double>[
        0.0,
        stopOpaque * 0.85,
        stopOpaque * 0.97,
        stopTransparent,
      ],
    );

    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true
      ..shader = gradient.createShader(bounds);

    canvas.drawPath(outline, border);
  }

  @override
  bool shouldRepaint(covariant _BubblePainter old) {
    return old.color != color ||
        old.tailSide != tailSide ||
        old.elevation != elevation ||
        old.radius != radius ||
        old.tailWidth != tailWidth ||
        old.tailHeight != tailHeight ||
        old.tailOffsetFromBottom != tailOffsetFromBottom ||
        old.borderColor != borderColor ||
        old.borderWidth != borderWidth;
  }
}
