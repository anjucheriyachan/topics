import 'package:flutter/material.dart';
import '../../../../shared/widgets/topic_list_screen.dart';

class TransitionScreen extends StatefulWidget {
  const TransitionScreen({super.key});

  @override
  State<TransitionScreen> createState() => _TransitionScreenState();
}

class _TransitionScreenState extends State<TransitionScreen> {
  @override
  void initState() {
    super.initState();
    // Wait for audio to complete (estimated 4-5 seconds) + 1.5 second delay
    // Total: ~6-7 seconds to ensure audio finishes before navigation
    Future.delayed(const Duration(seconds: 7), () {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const TopicListScreen()),
          (route) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/yellowBackGround.webp'),
          fit: BoxFit.cover,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Happy AptY character
              SizedBox(
                width: 200,
                height: 200,
                child: Image.asset(
                  'assets/images/happy.webp',
                  fit: BoxFit.contain,
                ),
              ),

              const Text(
                "Now let's meet letter S!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28, // Design spec: 28px for titles
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB93A14), // Dark Red from palette
                  letterSpacing: 0.5,
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      Icons.arrow_forward_ios_outlined,
                      size: 28, // Design spec: 28px for arrow icons
                      color: Color(0xFFFF8A65), // Primary Orange
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
