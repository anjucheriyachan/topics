import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../shared/widgets/feedback.dart';
import '../../../shared/widgets/new_app_bar.dart';
import '../bloc/s_detective_bloc.dart';
import '../models/data.dart';
import '../../../shared/widgets/opening_screen_widget.dart';
import '../widgets/letter_grid_widget.dart';
import '../widgets/hint_dialog_widget.dart';
import '../../../shared/widgets/celebration_widget.dart';

class SDetectiveScreen extends StatefulWidget {
  final SDetectiveChapterData chapterData;

  const SDetectiveScreen({super.key, required this.chapterData});

  @override
  State<SDetectiveScreen> createState() => _SDetectiveScreenState();
}

class _SDetectiveScreenState extends State<SDetectiveScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SDetectiveBloc(chapterData: widget.chapterData),
      child: SDetectiveView(chapterData: widget.chapterData),
    );
  }
}

class SDetectiveView extends StatefulWidget {
  final SDetectiveChapterData chapterData;

  const SDetectiveView({super.key, required this.chapterData});

  @override
  State<SDetectiveView> createState() => _SDetectiveViewState();
}

class _SDetectiveViewState extends State<SDetectiveView> {
  late AudioPlayer _audioPlayer;
  bool _hasPlayedIntroAudio = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playIntroAudio() async {
    if (_hasPlayedIntroAudio) return;

    try {
      await _audioPlayer.play(AssetSource('sounds/intro/intro_1.mp3'));
      _hasPlayedIntroAudio = true;
    } catch (e) {
      // Handle audio playback error silently
      debugPrint('Error playing intro audio: $e');
    }
  }

  // Extract title using targetWords[0] instead of subtitle
  String get displayTitle {
    final targetLetter = widget.chapterData.targetWords[0].toUpperCase();
    return 'Find all the $targetLetter';
  }

  // Get total number of target letters (both uppercase and lowercase S)
  int get totalTargetLetters {
    return widget.chapterData.targetLetterCount;
  }

  // Get instruction text from expectedWords
  String get instructionText {
    if (widget.chapterData.expectedWords.isNotEmpty &&
        widget.chapterData.expectedWords.length > 1) {
      final instructionGroup =
          widget.chapterData.expectedWords[1] as List<dynamic>?;
      if (instructionGroup != null && instructionGroup.isNotEmpty) {
        return instructionGroup[0].toString();
      }
    }
    // Use targetWords[0] instead of hardcoded text
    final targetLetter = widget.chapterData.targetWords[0].toUpperCase();
    return 'Find all the big $targetLetter and small ${targetLetter.toLowerCase()} letters!';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<SDetectiveBloc, SDetectiveState>(
        builder: (context, state) {
          switch (state.phase) {
            case GamePhase.opening:
              return OpeningScreenWidget(
                chapterData: _convertToMap(widget.chapterData),
                onStart: () {
                  context.read<SDetectiveBloc>().add(StartGameEvent());
                },
              );

            case GamePhase.playing:
              return _buildGameScreen(context, state);

            case GamePhase.hintDialog:
              return _buildGameScreenWithHint(context, state);

            case GamePhase.celebrating:
              return CelebrationWidget(
                chapterData: _convertToMap(widget.chapterData),
                onComplete: () {
                  // Navigate back to topic list screen
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              );
          }
        },
      ),
    );
  }

  // Helper method to convert SDetectiveChapterData to Map for widgets that still need it
  Map<String, dynamic> _convertToMap(SDetectiveChapterData data) {
    return {
      'id': data.id,
      'chapterType': data.chapterType,
      'activityType': data.activityType,
      'title': data.title,
      'subtitle': data.subtitle,
      'targetWords': data.targetWords,
      'introAudios': data.introAudios,
      'successAudios': data.successAudios,
      'failAudios': data.failAudios,
      'roundPrompts': data.roundPrompts,
      'finishAudios': data.finishAudios,
      'buttonText': data.buttonText,
      'expectedWords': data.expectedWords,
    };
  }

  Widget _buildGameScreen(BuildContext context, SDetectiveState state) {
    // Play intro audio when game screen starts
    _playIntroAudio();

    // Show instruction text until first correct tap (foundCount > 0)
    final showInstruction = state.foundCount == 0;

    return Stack(
      children: [
        // Background and game content
        Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/yellowBackGround.webp'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header - Back button
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    color: const Color(0xFF524643),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),

                // Title with Apty image
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/apty_lens.webp',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$displayTitle! ',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB93A14),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                SizedBox(
                  height: 60,
                  child: SimpleStarRow(
                    key: ValueKey('game_stars_${state.foundCount}'),
                    foundCount: state.foundCount,
                    totalStars: totalTargetLetters,
                    size: 30,
                    spacing: 2,
                  ),
                ),

                const SizedBox(height: 20),

                // Grid Area - using consistent key across phases
                LetterGridWidget(
                  key: const ValueKey('game_grid'),
                  letters: state.letters,
                  onLetterTap: (row, col) {
                    context.read<SDetectiveBloc>().add(
                      LetterTappedEvent(row: row, col: col),
                    );
                  },
                  hintLetterIndex: state.hintLetterIndex,
                  targetLetter: widget.chapterData.targetLetter,
                ),

                const Spacer(),

                // Instruction text at bottom - with fade animation
                AnimatedOpacity(
                  opacity: showInstruction ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 500),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Text(
                      instructionText,
                      style: const TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF524643),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Centered Feedback Message Overlay
        if (state.showFeedback && state.feedbackMessage.isNotEmpty)
          FeedbackOverlay(
            message: state.feedbackMessage,
            onDismiss: () {
              context.read<SDetectiveBloc>().add(HideFeedbackEvent());
            },
          ),
      ],
    );
  }

  Widget _buildGameScreenWithHint(BuildContext context, SDetectiveState state) {
    // Show instruction text until first correct tap (foundCount > 0)
    final showInstruction = state.foundCount == 0;

    return Stack(
      children: [
        // Background and game content - DUPLICATE to avoid rebuilding
        Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/yellowBackGround.webp'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header - Back button
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    color: const Color(0xFF524643),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),

                // Title with Apty image
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/apty_lens.webp',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$displayTitle! ',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB93A14),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                SimpleStarRow(
                  key: ValueKey('hint_stars_${state.foundCount}'),
                  foundCount: state.foundCount,
                  totalStars: totalTargetLetters,
                  size: 30,
                  spacing: 2,
                ),

                const SizedBox(height: 20),

                // Grid Area - using consistent key across phases
                LetterGridWidget(
                  key: const ValueKey('game_grid'),
                  letters: state.letters,
                  onLetterTap: (row, col) {
                    context.read<SDetectiveBloc>().add(
                      LetterTappedEvent(row: row, col: col),
                    );
                  },
                  hintLetterIndex: state.hintLetterIndex,
                  targetLetter: widget.chapterData.targetLetter,
                ),

                const Spacer(),

                // Instruction text at bottom - with fade animation
                AnimatedOpacity(
                  opacity: showInstruction ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 500),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Text(
                      instructionText,
                      style: const TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF524643),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const Spacer(),

                const Spacer(),
              ],
            ),
          ),
        ),

        // Hint dialog overlay
        Container(
          color: Colors.black.withOpacity(0.5),
          child: Center(
            child: HintDialogWidget(
              chapterData: _convertToMap(widget.chapterData),
              onShowHint: () {
                context.read<SDetectiveBloc>().add(ShowHintLetterEvent());
              },
              onKeepTrying: () {
                context.read<SDetectiveBloc>().add(DismissHintEvent());
              },
            ),
          ),
        ),

        // Centered Feedback Message Overlay (if any)
        if (state.showFeedback && state.feedbackMessage.isNotEmpty)
          FeedbackOverlay(
            message: state.feedbackMessage,
            onDismiss: () {
              context.read<SDetectiveBloc>().add(HideFeedbackEvent());
            },
          ),
      ],
    );
  }
}
