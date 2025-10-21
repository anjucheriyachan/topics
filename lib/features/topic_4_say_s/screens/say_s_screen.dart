import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/say_s_bloc.dart';
import '../bloc/say_s_state.dart';
import '../models/say_s_models.dart';
import 'opening_screen.dart';
import 'practice_rounds_screen.dart';
import 'watch_rounds_screen.dart';
import 'achievement_screen.dart';
import 'transition_screen.dart';

class SaySScreen extends StatelessWidget {
  const SaySScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SaySBloc(),
      child: Scaffold(
        body: BlocBuilder<SaySBloc, SaySState>(
          builder: (context, state) {
            switch (state.screen) {
              case ActivityScreen.opening:
                return const OpeningScreen();
              case ActivityScreen.rounds:
                return state.mode == ActivityMode.practice
                    ? const PracticeRoundsScreen()
                    : const WatchRoundsScreen();
              case ActivityScreen.achievement:
                return const AchievementScreen();
              case ActivityScreen.transition:
                return const TransitionScreen();
            }
          },
        ),
      ),
    );
  }
}
