import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import '../bloc/speech_practice_bloc.dart';
import '../models/speech_practice_event.dart';
import '../models/speech_practice_state.dart';
import '../widgets/apty_circle_widget.dart';
import '../../../shared/widgets/topic_list_screen.dart';

class ListenOnlyScreen extends StatefulWidget {
  const ListenOnlyScreen({super.key});

  @override
  State<ListenOnlyScreen> createState() => _ListenOnlyScreenState();
}

class _ListenOnlyScreenState extends State<ListenOnlyScreen>
    with SingleTickerProviderStateMixin {
  late AudioPlayer _audioPlayer;
  late AnimationController _earFillController;
  int _lastWordIndex = -1;
  bool _isPlaying = false;
  bool _isEarFilling = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _earFillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000), // Fill over 3 seconds
    );

    // Play word and start ear animation after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<SpeechPracticeBloc>();
      _lastWordIndex = bloc.state.currentWordIndex;
      debugPrint(
        '🎬 ListenOnly: initState - starting with word $_lastWordIndex',
      );
      _playWordAndAnimate();
    });
  }

  void _checkAndPlayNewWord(int currentIndex) {
    debugPrint(
      '🔍 _checkAndPlayNewWord: _lastWordIndex=$_lastWordIndex, currentIndex=$currentIndex',
    );

    if (_lastWordIndex != currentIndex) {
      debugPrint(
        '🔄 ListenOnly: Word changed from $_lastWordIndex to $currentIndex',
      );
      _lastWordIndex = currentIndex;

      // Cancel any ongoing playback
      _isPlaying = false;
      _isEarFilling = false;
      _audioPlayer.stop();
      _earFillController.reset();

      setState(() {}); // Rebuild to show empty ear

      // Start new word playback
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted && _lastWordIndex == currentIndex) {
          debugPrint('▶️ ListenOnly: Starting playback for word $currentIndex');
          _playWordAndAnimate();
        }
      });
    } else {
      debugPrint('⏭️ Same index, skipping playback');
    }
  }

  Future<void> _playWordAndAnimate() async {
    if (!mounted || _isPlaying) {
      debugPrint(
        '⚠️ ListenOnly: Skipping playback - mounted: $mounted, isPlaying: $_isPlaying',
      );
      return;
    }

    _isPlaying = true;

    final bloc = context.read<SpeechPracticeBloc>();
    final state = bloc.state;
    final wordName = state.currentWord.word.toLowerCase();

    debugPrint('🎵 ListenOnly: Playing word "$wordName"');

    try {
      // Play word audio once (Audio #4, #5, or #6: "Sun!", "Snake!", "Sand!")
      // Capitalize first letter only (Sun.mp3, Snake.mp3, Sand.mp3)
      final wordNameCapitalized =
          wordName[0].toUpperCase() + wordName.substring(1).toLowerCase();
      await _audioPlayer.play(
        AssetSource('sounds/topic_8/word_intros/$wordNameCapitalized.mp3'),
      );

      // Wait for audio to complete (approximately 1.5 seconds)
      await Future.delayed(const Duration(milliseconds: 1500));

      if (!mounted || !_isPlaying) {
        debugPrint(
          '⏹️ ListenOnly: Stopped after play - mounted: $mounted, isPlaying: $_isPlaying',
        );
        return;
      }

      debugPrint('👂 ListenOnly: Starting ear fill animation');
      // Start ear fill animation (3 seconds)
      setState(() {
        _isEarFilling = true;
      });
      _earFillController.forward();

      // Wait for ear fill animation to complete
      await Future.delayed(const Duration(milliseconds: 3000));

      if (!mounted || !_isPlaying) {
        debugPrint(
          '⏹️ ListenOnly: Stopped after ear fill - mounted: $mounted, isPlaying: $_isPlaying',
        );
        return;
      }

      _isPlaying = false;
      setState(() {
        _isEarFilling = false;
      });

      debugPrint(
        '✅ ListenOnly: Completed "$wordName", dispatching NextWordEvent',
      );
      // Move to next word (bloc will handle marking stars and checking completion)
      bloc.add(NextWordEvent());

      debugPrint('📤 NextWordEvent dispatched, waiting for state update...');
    } catch (e) {
      _isPlaying = false;
      debugPrint('❌ Error in listen-only mode: $e');
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _earFillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

    return BlocListener<SpeechPracticeBloc, SpeechPracticeState>(
      listener: (context, state) {
        debugPrint(
          '📢 BlocListener: State changed, currentWordIndex=${state.currentWordIndex}',
        );
        _checkAndPlayNewWord(state.currentWordIndex);
      },
      child: BlocBuilder<SpeechPracticeBloc, SpeechPracticeState>(
        builder: (context, state) {
          // Safety check - don't render if we're beyond the word list
          if (state.currentWordIndex >= state.words.length) {
            return const SizedBox.shrink();
          }

          final currentWord = state.currentWord;

          return Column(
            children: [
              // Header with back button and Apty circle
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, size: 20),
                      color: const Color(0xFF524643),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const TopicListScreen(),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    // Apty Circle - Right side of back button
                    ApTYCircleWidget(state: ApTYState.headphones, size: 50),
                  ],
                ),
              ),

              // Main content
              Expanded(
                child: Column(
                  children: [
                    const Spacer(flex: 2),

                    // Title - Larger and more prominent
                    Text(
                      currentWord.word,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 40 : 48,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFB93A14),
                        letterSpacing: 1.5,
                        height: 1.2,
                      ),
                    ),

                    const Spacer(flex: 1),

                    // Word emoji
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: EdgeInsets.all(isSmallScreen ? 20 : 30),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 15,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          currentWord.emoji,
                          style: TextStyle(fontSize: isSmallScreen ? 100 : 120),
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Ear icon with fill animation
                    AnimatedBuilder(
                      animation: _earFillController,
                      builder: (context, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            // Background circle
                            Container(
                              width: isSmallScreen ? 80 : 100,
                              height: isSmallScreen ? 80 : 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.blue.withOpacity(0.1),
                              ),
                            ),
                            // Filling circle
                            Container(
                              width: isSmallScreen ? 80 : 100,
                              height: isSmallScreen ? 80 : 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  stops: [
                                    0,
                                    _earFillController.value,
                                    _earFillController.value,
                                    1,
                                  ],
                                  colors: [
                                    Colors.blue,
                                    Colors.blue,
                                    Colors.transparent,
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            // Ear icon
                            Icon(
                              Icons.hearing,
                              size: isSmallScreen ? 40 : 50,
                              color: _earFillController.value > 0.5
                                  ? Colors.white
                                  : Colors.blue,
                            ),
                          ],
                        );
                      },
                    ),

                    SizedBox(height: isSmallScreen ? 20 : 25),

                    // Status text
                    Text(
                      _isEarFilling ? 'Listening...' : 'Listen',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 16 : 18,
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const Spacer(flex: 4),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
