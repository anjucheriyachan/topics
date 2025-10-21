import 'package:flutter/material.dart';

class TransitionScreen extends StatefulWidget {
  const TransitionScreen({super.key});

  @override
  State<TransitionScreen> createState() => _TransitionScreenState();
}

class _TransitionScreenState extends State<TransitionScreen> {
  @override
  void initState() {
    super.initState();

    // Wait 3 seconds for transition
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        // Transition complete - navigate to Topic 9 or next screen
        // For now, just pop back
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Invisible transition - no loader shown between words
    return const SizedBox.shrink();
  }
}
