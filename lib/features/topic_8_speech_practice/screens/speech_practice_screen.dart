import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/speech_practice_bloc.dart';
import '../models/speech_practice_state.dart';
import 'parent_tip_screen.dart';
import 'listen_mode_screen.dart';
import 'opening_screen.dart';
import 'word_ready_screen.dart';
import 'listen_only_screen.dart';
import 'achievement_screen.dart';
import 'summary_screen.dart';
import 'transition_screen.dart';

class SpeechPracticeScreen extends StatelessWidget {
  const SpeechPracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Disable back navigation
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/yellowBackGround.webp'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: BlocBuilder<SpeechPracticeBloc, SpeechPracticeState>(
              builder: (context, state) {
                // No animation for word changes, only for different screens
                return _buildScreen(state);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScreen(SpeechPracticeState state) {
    switch (state.phase) {
      case GamePhase.parentTip:
        return const ParentTipScreen(key: ValueKey('parent-tip'));
      case GamePhase.listenMode:
        return const ListenModeScreen(key: ValueKey('listen-mode'));
      case GamePhase.opening:
        return const OpeningScreen(key: ValueKey('opening'));
      case GamePhase.wordReady:
      case GamePhase.recording:
      case GamePhase.soundDetected:
      case GamePhase.noSound:
      case GamePhase.processing:
      case GamePhase.result:
        // Use different screen based on listen-only mode
        if (state.isListenOnlyMode) {
          return const ListenOnlyScreen(key: ValueKey('listen-only'));
        } else {
          return const WordReadyScreen(key: ValueKey('word-ready'));
        }
      case GamePhase.transition:
        return const TransitionScreen(key: ValueKey('transition'));
      case GamePhase.achievement:
        return const AchievementScreen(key: ValueKey('achievement'));
      case GamePhase.summary:
        return const SummaryScreen(key: ValueKey('summary'));
    }
  }
}
