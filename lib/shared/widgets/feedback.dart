// Separate widget for feedback overlay with auto-dismiss
import 'dart:async';

import 'package:flutter/material.dart';

class FeedbackOverlay extends StatefulWidget {
  final String message;
  final VoidCallback onDismiss;

  const FeedbackOverlay({
    super.key,
    required this.message,
    required this.onDismiss,
  });

  @override
  State<FeedbackOverlay> createState() => _FeedbackOverlayState();
}

class _FeedbackOverlayState extends State<FeedbackOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Start fade-in animation
    _controller.forward();

    // Auto-dismiss after 3 seconds
    _dismissTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        _controller.reverse().then((_) {
          if (mounted) {
            widget.onDismiss();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 24,
                    ),
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Text(
                      _getMessageWithEmoji(widget.message),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: _getFeedbackColor(widget.message),
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _getMessageWithEmoji(String message) {
    if (message.contains('Yes!')) return '👍 $message';
    if (message.contains('Great!')) return '⭐ $message';
    if (message.contains('Nice!')) return '✨ $message';
    if (message.contains('Good!')) return '👏 $message';
    if (message.contains('One more!')) return '🎯 $message';
    if (message.contains('Perfect!')) return '🌟 $message';
    if (message.contains('Look for S!')) return '🔍 $message';
    if (message.contains('Find the curvy S!')) return '👀 $message';
    if (message.contains('Look here!')) return '👉 $message';
    if (message.contains('Need help?')) return 'ℹ️ $message';
    return message;
  }

  Color _getFeedbackColor(String message) {
    // Success messages - green
    if (message.contains('Yes!') ||
        message.contains('Great!') ||
        message.contains('Nice!') ||
        message.contains('Good!') ||
        message.contains('One more!') ||
        message.contains('Perfect!')) {
      return const Color(0xFF4CAF50); // Green
    }

    // Error/Encouragement messages - red
    if (message.contains('Need help?') ||
        message.contains('Look for S!') ||
        message.contains('Find the curvy S!')) {
      return const Color(0xFFFF5722); // Red/Orange
    }

    return const Color(0xFF2196F3); // Default blue
  }
}
