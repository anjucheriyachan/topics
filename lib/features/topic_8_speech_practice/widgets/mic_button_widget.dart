import 'package:flutter/material.dart';

enum MicState { ready, recording, detected, noSound }

class MicButton extends StatefulWidget {
  final MicState state;
  final VoidCallback? onPressed;

  const MicButton({super.key, required this.state, this.onPressed});

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    if (widget.state == MicState.ready) {
      _controller.repeat(reverse: true);
    } else if (widget.state == MicState.recording) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(MicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == MicState.ready) {
      _controller.repeat(reverse: true);
    } else if (widget.state == MicState.recording) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color buttonColor;
    switch (widget.state) {
      case MicState.ready:
        buttonColor = const Color(0xFFB93A14);
        break;
      case MicState.recording:
        buttonColor = const Color(0xFF10b981);
        break;
      case MicState.detected:
        buttonColor = const Color(0xFF10b981);
        break;
      case MicState.noSound:
        buttonColor = const Color(0xFFef4444);
        break;
    }

    return GestureDetector(
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: buttonColor,
              boxShadow: [
                BoxShadow(
                  color: buttonColor.withOpacity(0.5),
                  blurRadius: widget.state == MicState.ready
                      ? 15 + (_controller.value * 5)
                      : 20,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (widget.state == MicState.recording)
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF10b981),
                        width: 3,
                      ),
                    ),
                  ),
                const Icon(Icons.mic, size: 60, color: Colors.white),
                if (widget.state == MicState.recording)
                  const Positioned(
                    bottom: 30,
                    child: Text(
                      '~~~~',
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
