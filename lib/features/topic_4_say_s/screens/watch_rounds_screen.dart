import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/say_s_bloc.dart';
import '../bloc/say_s_state.dart';
import '../widgets/progress_circles_widget.dart';

class WatchRoundsScreen extends StatelessWidget {
  const WatchRoundsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaySBloc, SaySState>(
      builder: (context, state) {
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
                  ProgressCircles(
                    completedRounds: state.completedRounds,
                    currentRound: state.currentRound,
                  ),

                  if (state.currentRound == 0)
                    const Text(
                      "Let's watch together!",
                      style: TextStyle(
                        fontSize: 24, // Design spec for titles
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB93A14), // Dark Red from palette
                        letterSpacing: 0.5,
                      ),
                    ),
                  if (state.currentRound != 0)
                    const Text(
                      "Watch!",
                      style: TextStyle(
                        fontSize: 24, // Design spec for titles
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB93A14), // Dark Red from palette
                        letterSpacing: 0.5,
                      ),
                    ),

                  Container(
                    width: 300, // Design spec: character container size
                    height: 300,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 25,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(10), // Design spec padding
                    child: ClipOval(
                      child: Image.asset(
                        state.currentRound == 0
                            ? 'assets/images/S_mouth.png' // Show S_mouth when "Let's watch together!"
                            : 'assets/images/Sound_S.gif', // Show GIF when round starts
                        width: 200,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  // Happy AptY character
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: Image.asset(
                      'assets/images/happy.webp',
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
