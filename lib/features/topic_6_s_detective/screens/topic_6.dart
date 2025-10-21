import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import '../../../shared/widgets/star_row.dart';

// ===== MODELS =====
// models/letter_model.dart
class LetterModel {
  final String letter;
  final int row;
  final int col;
  final bool isTarget;
  bool isFound;
  bool isWrongTapped;
  bool isHinted;
  bool isAnimating;

  LetterModel({
    required this.letter,
    required this.row,
    required this.col,
    required this.isTarget,
    this.isFound = false,
    this.isWrongTapped = false,
    this.isHinted = false,
    this.isAnimating = false,
  });

  LetterModel copyWith({
    bool? isFound,
    bool? isWrongTapped,
    bool? isHinted,
    bool? isAnimating,
  }) {
    return LetterModel(
      letter: letter,
      row: row,
      col: col,
      isTarget: isTarget,
      isFound: isFound ?? this.isFound,
      isWrongTapped: isWrongTapped ?? this.isWrongTapped,
      isHinted: isHinted ?? this.isHinted,
      isAnimating: isAnimating ?? this.isAnimating,
    );
  }
}

// models/audio_feedback.dart
class AudioFeedback {
  final String text;
  final String? audioUrl;
  final Duration duration;

  AudioFeedback({required this.text, this.audioUrl, required this.duration});
}

// ===== EVENTS =====
// bloc/s_detective_event.dart
abstract class SDetectiveEvent {}

class StartGameEvent extends SDetectiveEvent {}

class LetterTappedEvent extends SDetectiveEvent {
  final int index;
  LetterTappedEvent(this.index);
}

class ShowHintEvent extends SDetectiveEvent {}

class KeepTryingEvent extends SDetectiveEvent {}

class RestartGameEvent extends SDetectiveEvent {}

class ProceedToNextTopicEvent extends SDetectiveEvent {}

class PlayAudioEvent extends SDetectiveEvent {
  final String audioUrl;
  PlayAudioEvent(this.audioUrl);
}

// ===== STATES =====
// bloc/s_detective_state.dart
abstract class SDetectiveState {}

class OpeningScreenState extends SDetectiveState {}

class GameInProgressState extends SDetectiveState {
  final List<LetterModel> letters;
  final int starsEarned;
  final int wrongTapCount;
  final DateTime startTime;
  final AudioFeedback? currentFeedback;
  final bool showHintDialog;
  final int? animatingStarIndex;

  GameInProgressState({
    required this.letters,
    required this.starsEarned,
    required this.wrongTapCount,
    required this.startTime,
    this.currentFeedback,
    this.showHintDialog = false,
    this.animatingStarIndex,
  });

  GameInProgressState copyWith({
    List<LetterModel>? letters,
    int? starsEarned,
    int? wrongTapCount,
    AudioFeedback? currentFeedback,
    bool? showHintDialog,
    bool clearFeedback = false,
    int? animatingStarIndex,
    bool clearAnimatingStarIndex = false,
  }) {
    return GameInProgressState(
      letters: letters ?? this.letters,
      starsEarned: starsEarned ?? this.starsEarned,
      wrongTapCount: wrongTapCount ?? this.wrongTapCount,
      startTime: startTime,
      currentFeedback: clearFeedback
          ? null
          : (currentFeedback ?? this.currentFeedback),
      showHintDialog: showHintDialog ?? this.showHintDialog,
      animatingStarIndex: clearAnimatingStarIndex
          ? null
          : (animatingStarIndex ?? this.animatingStarIndex),
    );
  }
}

class CelebrationState extends SDetectiveState {
  final List<LetterModel> foundLetters;
  final AudioFeedback? audioFeedback;

  CelebrationState({required this.foundLetters, this.audioFeedback});
}

class TransitionState extends SDetectiveState {
  final AudioFeedback? audioFeedback;

  TransitionState({this.audioFeedback});
}

// ===== BLOC =====
// bloc/s_detective_bloc.dart

class SDetectiveBloc extends Bloc<SDetectiveEvent, SDetectiveState> {
  Timer? _hintTimer;

  // Audio feedback configurations (can be loaded from backend)
  final Map<int, AudioFeedback> correctFeedbacks = {
    1: AudioFeedback(text: "Yes!", duration: Duration(milliseconds: 500)),
    2: AudioFeedback(text: "Great!", duration: Duration(milliseconds: 500)),
    3: AudioFeedback(text: "Nice!", duration: Duration(milliseconds: 500)),
    4: AudioFeedback(text: "Good!", duration: Duration(milliseconds: 500)),
    5: AudioFeedback(text: "One more!", duration: Duration(seconds: 1)),
    6: AudioFeedback(text: "Perfect!", duration: Duration(seconds: 1)),
  };

  SDetectiveBloc() : super(OpeningScreenState()) {
    on<StartGameEvent>(_onStartGame);
    on<LetterTappedEvent>(_onLetterTapped);
    on<ShowHintEvent>(_onShowHint);
    on<KeepTryingEvent>(_onKeepTrying);
    on<RestartGameEvent>(_onRestartGame);
    on<ProceedToNextTopicEvent>(_onProceedToNextTopic);
    on<PlayAudioEvent>(_onPlayAudio);
  }

  void _onStartGame(StartGameEvent event, Emitter<SDetectiveState> emit) {
    final letters = _generateLetterGrid();
    _startHintTimer();
    emit(
      GameInProgressState(
        letters: letters,
        starsEarned: 0,
        wrongTapCount: 0,
        startTime: DateTime.now(),
      ),
    );
  }

  List<LetterModel> _generateLetterGrid() {
    return [
      // Row 1
      LetterModel(letter: 'S', row: 0, col: 0, isTarget: true),
      LetterModel(letter: 'C', row: 0, col: 1, isTarget: false),
      LetterModel(letter: 's', row: 0, col: 2, isTarget: true),
      LetterModel(letter: 'c', row: 0, col: 3, isTarget: false),
      // Row 2
      LetterModel(letter: 'O', row: 1, col: 0, isTarget: false),
      LetterModel(letter: 'S', row: 1, col: 1, isTarget: true),
      LetterModel(letter: 'o', row: 1, col: 2, isTarget: false),
      LetterModel(letter: 's', row: 1, col: 3, isTarget: true),
      // Row 3
      LetterModel(letter: 'G', row: 2, col: 0, isTarget: false),
      LetterModel(letter: 'S', row: 2, col: 1, isTarget: true),
      LetterModel(letter: 'e', row: 2, col: 2, isTarget: false),
      LetterModel(letter: 's', row: 2, col: 3, isTarget: true),
    ];
  }

  void _onLetterTapped(
    LetterTappedEvent event,
    Emitter<SDetectiveState> emit,
  ) async {
    if (state is GameInProgressState) {
      final currentState = state as GameInProgressState;
      final tappedLetter = currentState.letters[event.index];

      if (tappedLetter.isFound || tappedLetter.isAnimating) return;

      final updatedLetters = List<LetterModel>.from(currentState.letters);

      if (tappedLetter.isTarget) {
        // Mark as animating
        updatedLetters[event.index] = tappedLetter.copyWith(isAnimating: true);
        emit(currentState.copyWith(letters: updatedLetters));

        // Wait for animation to complete
        await Future.delayed(Duration(milliseconds: 1000));

        // Mark as found
        updatedLetters[event.index] = updatedLetters[event.index].copyWith(
          isFound: true,
          isAnimating: false,
        );

        final newStarsEarned = currentState.starsEarned + 1;
        final feedback = correctFeedbacks[newStarsEarned];

        if (newStarsEarned == 6) {
          // All letters found!
          _hintTimer?.cancel();
          emit(
            CelebrationState(
              foundLetters: updatedLetters
                  .where((l) => l.isTarget && l.isFound)
                  .toList(),
              audioFeedback: AudioFeedback(
                text: "You found them all! Great job, detective!",
                duration: Duration(seconds: 3),
              ),
            ),
          );

          // Auto-transition after 8 seconds
          Future.delayed(Duration(seconds: 8), () {
            add(ProceedToNextTopicEvent());
          });
        } else {
          emit(
            currentState.copyWith(
              letters: updatedLetters,
              starsEarned: newStarsEarned,
              currentFeedback: feedback,
              animatingStarIndex: newStarsEarned - 1,
            ),
          );

          // Clear feedback after duration
          Future.delayed(feedback?.duration ?? Duration(seconds: 1), () {
            if (state is GameInProgressState) {
              emit(
                (state as GameInProgressState).copyWith(
                  clearFeedback: true,
                  clearAnimatingStarIndex: true,
                ),
              );
            }
          });
        }
      } else {
        // Wrong letter tapped
        updatedLetters[event.index] = tappedLetter.copyWith(
          isWrongTapped: true,
        );
        final newWrongTapCount = currentState.wrongTapCount + 1;

        AudioFeedback? feedback;
        if (newWrongTapCount == 3) {
          feedback = AudioFeedback(
            text: "Look for S!",
            duration: Duration(seconds: 1),
          );
        } else if (newWrongTapCount == 6) {
          feedback = AudioFeedback(
            text: "Find the curvy S!",
            duration: Duration(milliseconds: 1500),
          );
        }

        bool showHintDialog = newWrongTapCount >= 10;

        emit(
          currentState.copyWith(
            letters: updatedLetters,
            wrongTapCount: newWrongTapCount,
            currentFeedback: feedback,
            showHintDialog: showHintDialog,
          ),
        );

        // Reset wrong tap animation after delay
        Future.delayed(Duration(milliseconds: 600), () {
          if (state is GameInProgressState) {
            final resetLetters = List<LetterModel>.from(
              (state as GameInProgressState).letters,
            );
            resetLetters[event.index] = resetLetters[event.index].copyWith(
              isWrongTapped: false,
            );
            emit(
              (state as GameInProgressState).copyWith(
                letters: resetLetters,
                clearFeedback: feedback != null,
              ),
            );
          }
        });
      }
    }
  }

  void _onShowHint(ShowHintEvent event, Emitter<SDetectiveState> emit) {
    if (state is GameInProgressState) {
      final currentState = state as GameInProgressState;
      final updatedLetters = List<LetterModel>.from(currentState.letters);

      // Find an unfound S letter
      final unfoundIndex = updatedLetters.indexWhere(
        (l) => l.isTarget && !l.isFound && !l.isAnimating,
      );
      if (unfoundIndex != -1) {
        updatedLetters[unfoundIndex] = updatedLetters[unfoundIndex].copyWith(
          isHinted: true,
        );
      }

      emit(
        currentState.copyWith(
          letters: updatedLetters,
          showHintDialog: false,
          currentFeedback: AudioFeedback(
            text: "Look here!",
            duration: Duration(milliseconds: 800),
          ),
        ),
      );

      // Remove hint after 3 seconds
      Future.delayed(Duration(seconds: 3), () {
        if (state is GameInProgressState) {
          final resetLetters = List<LetterModel>.from(
            (state as GameInProgressState).letters,
          );
          if (unfoundIndex != -1) {
            resetLetters[unfoundIndex] = resetLetters[unfoundIndex].copyWith(
              isHinted: false,
            );
          }
          emit(
            (state as GameInProgressState).copyWith(
              letters: resetLetters,
              clearFeedback: true,
            ),
          );
        }
      });
    }
  }

  void _onKeepTrying(KeepTryingEvent event, Emitter<SDetectiveState> emit) {
    if (state is GameInProgressState) {
      emit((state as GameInProgressState).copyWith(showHintDialog: false));
    }
  }

  void _onRestartGame(RestartGameEvent event, Emitter<SDetectiveState> emit) {
    _hintTimer?.cancel();
    emit(OpeningScreenState());
  }

  void _onProceedToNextTopic(
    ProceedToNextTopicEvent event,
    Emitter<SDetectiveState> emit,
  ) {
    emit(
      TransitionState(
        audioFeedback: AudioFeedback(
          text: "Now let's learn S words!",
          duration: Duration(milliseconds: 1500),
        ),
      ),
    );
  }

  void _onPlayAudio(PlayAudioEvent event, Emitter<SDetectiveState> emit) {
    // This can be connected to your backend audio service
    // For now, it's a placeholder for audio URL handling
    print('Playing audio from: ${event.audioUrl}');
  }

  void _startHintTimer() {
    _hintTimer?.cancel();
    _hintTimer = Timer(Duration(seconds: 60), () {
      if (!isClosed && state is GameInProgressState) {
        final currentState = state as GameInProgressState;
        if (currentState.starsEarned < 6) {
          add(ShowHintEvent());
        }
      }
    });
  }

  @override
  Future<void> close() {
    _hintTimer?.cancel();
    return super.close();
  }
}

// ===== ANIMATIONS =====
// widgets/letter_animations.dart

class LetterAnimations {
  static Widget correctTapAnimation({
    required Widget child,
    required bool isAnimating,
    required VoidCallback onAnimationComplete,
  }) {
    if (!isAnimating) return child;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 1000),
      tween: Tween(begin: 0, end: 1),
      onEnd: onAnimationComplete,
      builder: (context, value, _) {
        // Animation phases
        double circleScale = 1.0;
        double circleOpacity = 1.0;
        Color circleColor = Colors.amber;
        double fillOpacity = 0.0;
        double letterScale = 1.0;

        if (value <= 0.2) {
          // Phase 1: Circle appears and scales
          circleScale = 1.0 + (0.1 * value / 0.2);
          circleOpacity = value / 0.2;
        } else if (value <= 0.3) {
          // Phase 2: Circle pulses
          double pulseProgress = (value - 0.2) / 0.1;
          circleScale = 1.1 + (0.1 * Curves.easeInOut.transform(pulseProgress));
        } else if (value <= 0.6) {
          // Phase 3: Circle fills with gold
          double fillProgress = (value - 0.3) / 0.3;
          fillOpacity = fillProgress * 0.3;
          circleScale = 1.1;
        } else {
          // Phase 4: Fly to star
          double flyProgress = (value - 0.6) / 0.4;
          circleOpacity = 1.0 - flyProgress;
          letterScale = 1.0 - (0.5 * flyProgress);
          fillOpacity = 0.3 * (1 - flyProgress);
        }

        return Transform.scale(
          scale: letterScale,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Golden circle
              if (circleOpacity > 0)
                Transform.scale(
                  scale: circleScale,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: circleColor.withOpacity(circleOpacity),
                        width: 2,
                      ),
                      color: circleColor.withOpacity(fillOpacity),
                    ),
                  ),
                ),

              // Letter
              Opacity(
                opacity: value < 0.6 ? 1.0 : (1.0 - ((value - 0.6) / 0.4)),
                child: child,
              ),

              // Sparkles
              if (value > 0.3 && value < 0.8)
                ...List.generate(5, (i) {
                  double angle = (i * 72) * 3.14159 / 180;
                  double distance = 30 * (value - 0.3);
                  double dx = distance * cos(angle);
                  double dy = distance * sin(angle);
                  return Positioned(
                    left: 34 + dx,
                    top: 34 + dy,
                    child: Icon(
                      Icons.auto_awesome,
                      size: 8,
                      color: Colors.amber.withOpacity(1.0 - (value - 0.3)),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  static Widget wrongTapAnimation({
    required Widget child,
    required bool isAnimating,
  }) {
    if (!isAnimating) return child;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600),
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, _) {
        double circleOpacity = 0.0;
        double circleScale = 1.0;
        double letterOpacity = 1.0;
        double wiggle = 0.0;

        if (value <= 0.1) {
          // Circle appears
          circleOpacity = value / 0.1;
        } else if (value <= 0.3) {
          // Circle pulses and letter dims
          circleOpacity = 1.0;
          double pulseProgress = (value - 0.1) / 0.2;
          circleScale =
              1.0 + (0.05 * Curves.easeInOut.transform(pulseProgress));
          letterOpacity = 1.0 - (0.4 * pulseProgress);
        } else if (value <= 0.5) {
          // Wiggle
          circleOpacity = 1.0 - ((value - 0.3) / 0.2);
          letterOpacity = 0.6;
          wiggle = Curves.elasticIn.transform((value - 0.3) / 0.2) * 3;
        } else {
          // Fade back
          letterOpacity = 0.6 + (0.4 * ((value - 0.5) / 0.5));
        }

        return Transform.translate(
          offset: Offset(wiggle, 0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (circleOpacity > 0)
                Transform.scale(
                  scale: circleScale,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.grey.withOpacity(circleOpacity),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              Opacity(opacity: letterOpacity, child: child),
            ],
          ),
        );
      },
    );
  }

  static Widget hintPulseAnimation({
    required Widget child,
    required bool showHint,
  }) {
    if (!showHint) return child;

    return TweenAnimationBuilder<double>(
      duration: Duration(seconds: 1),
      tween: Tween(begin: 0, end: 1),
      curve: Curves.easeInOut,
      builder: (context, value, _) {
        double scale = 1.0 + (0.2 * value);
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: scale,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.amber, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.3 + (0.2 * value)),
                      blurRadius: 10 + (5 * value),
                      spreadRadius: 2 + (2 * value),
                    ),
                  ],
                ),
              ),
            ),
            child,
          ],
        );
      },
    );
  }
}

// ===== MAIN SCREEN =====
// screens/s_detective_screen.dart

class SDetectiveScreen2 extends StatelessWidget {
  const SDetectiveScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SDetectiveBloc(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: BlocBuilder<SDetectiveBloc, SDetectiveState>(
            builder: (context, state) {
              if (state is OpeningScreenState) {
                return _OpeningScreen();
              } else if (state is GameInProgressState) {
                return _GameScreen(state: state);
              } else if (state is CelebrationState) {
                return _CelebrationScreen(state: state);
              } else if (state is TransitionState) {
                return _TransitionScreen(state: state);
              }
              return Container();
            },
          ),
        ),
      ),
    );
  }
}

// Opening Screen Widget
class _OpeningScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search, size: 32, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                'S Detective!',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          SizedBox(height: 40),

          // Character placeholder
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.face, size: 80, color: Colors.blue),
                Text('🔍', style: TextStyle(fontSize: 30)),
              ],
            ),
          ),

          SizedBox(height: 30),
          Text(
            'Help me find S letters!',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),

          SizedBox(height: 30),
          SimpleStarRow(foundCount: 0, totalStars: 6, size: 30, spacing: 2),

          SizedBox(height: 40),
          ElevatedButton(
            onPressed: () {
              context.read<SDetectiveBloc>().add(StartGameEvent());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Start Searching',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.check, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Game Screen Widget
class _GameScreen extends StatelessWidget {
  final GameInProgressState state;

  const _GameScreen({required this.state});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            // Header (12%)
            Flexible(
              flex: 12,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            children: [
                              Icon(Icons.search, color: Colors.blue, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'S Detective!',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SimpleStarRow(
                          foundCount: state.starsEarned,
                          totalStars: 6,
                          size: 24,
                          spacing: 2,
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.face, size: 20, color: Colors.blue),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Find all the S!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Grid Area (70%)
            Flexible(
              flex: 70,
              child: Center(
                child: Container(
                  constraints: BoxConstraints(maxWidth: 320),
                  padding: EdgeInsets.all(16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      childAspectRatio: 1,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 30,
                    ),
                    itemCount: state.letters.length,
                    itemBuilder: (context, index) {
                      final letter = state.letters[index];
                      return _LetterTile(
                        letter: letter,
                        onTap: () {
                          context.read<SDetectiveBloc>().add(
                            LetterTappedEvent(index),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),

            // Feedback Area (18%)
            Flexible(
              flex: 18,
              child: Container(
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (state.currentFeedback != null)
                      AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        child: Column(
                          children: [
                            Icon(Icons.thumb_up, color: Colors.green, size: 24),
                            SizedBox(height: 4),
                            Text(
                              state.currentFeedback!.text,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Hint Dialog
        if (state.showHintDialog) _HintDialog(),
      ],
    );
  }
}

// Letter Tile Widget
class _LetterTile extends StatelessWidget {
  final LetterModel letter;
  final VoidCallback onTap;

  const _LetterTile({required this.letter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (letter.isFound && !letter.isAnimating) {
      return SizedBox(width: 70, height: 70); // Empty space after found
    }

    Widget letterWidget = SizedBox(
      width: 60,
      height: 60,
      child: Center(
        child: Text(
          letter.letter,
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
      ),
    );

    // Apply animations based on state
    if (letter.isAnimating && letter.isTarget) {
      return LetterAnimations.correctTapAnimation(
        child: letterWidget,
        isAnimating: true,
        onAnimationComplete: () {}, // Handled by BLoC
      );
    }

    if (letter.isWrongTapped) {
      return GestureDetector(
        onTap: onTap,
        child: LetterAnimations.wrongTapAnimation(
          child: letterWidget,
          isAnimating: true,
        ),
      );
    }

    if (letter.isHinted) {
      return GestureDetector(
        onTap: onTap,
        child: LetterAnimations.hintPulseAnimation(
          child: letterWidget,
          showHint: true,
        ),
      );
    }

    // Normal state
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(35),
        ),
        alignment: Alignment.center,
        child: letterWidget,
      ),
    );
  }
}

// Hint Dialog Widget
class _HintDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: EdgeInsets.all(40),
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lightbulb, size: 40, color: Colors.amber),
              SizedBox(height: 16),
              Text(
                'Need a hint?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<SDetectiveBloc>().add(ShowHintEvent());
                    },
                    icon: Icon(Icons.lightbulb_outline, color: Colors.white),
                    label: Text(
                      'Show Me One',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<SDetectiveBloc>().add(KeepTryingEvent());
                    },
                    icon: Icon(Icons.check, color: Colors.white),
                    label: Text(
                      'Keep Trying',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Celebration Screen Widget
class _CelebrationScreen extends StatefulWidget {
  final CelebrationState state;

  const _CelebrationScreen({required this.state});

  @override
  _CelebrationScreenState createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends State<_CelebrationScreen>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _confettiController;
  late Animation<double> _bounceAnimation;
  late List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      duration: Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);

    _confettiController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _bounceAnimation = Tween<double>(begin: 0, end: -20).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    _particles = List.generate(20, (_) => _ConfettiParticle());
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.blue.shade50, Colors.amber.shade50],
            ),
          ),
        ),

        // Confetti animation
        AnimatedBuilder(
          animation: _confettiController,
          builder: (context, child) {
            return CustomPaint(
              size: Size.infinite,
              painter: _ConfettiPainter(
                particles: _particles,
                progress: _confettiController.value,
              ),
            );
          },
        ),

        // Main content
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '🎉 AMAZING DETECTIVE! 🎉',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),

              // Animated stars
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  6,
                  (index) => TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 500 + (index * 100)),
                    tween: Tween(begin: 0, end: 1),
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2),
                          child: Icon(
                            Icons.star,
                            size: 40,
                            color: Colors.amber,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              SizedBox(height: 40),

              // Bouncing S letters with circles
              AnimatedBuilder(
                animation: _bounceAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _bounceAnimation.value),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 6; i++)
                          Container(
                            margin: EdgeInsets.symmetric(horizontal: 8),
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.amber.shade100,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.amber, width: 2),
                            ),
                            child: Center(
                              child: Text(
                                i % 2 == 0 ? 'S' : 's',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber.shade800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),

              SizedBox(height: 40),

              // Character celebration
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.face, size: 60, color: Colors.blue),
                    Text('🎊', style: TextStyle(fontSize: 24)),
                  ],
                ),
              ),

              SizedBox(height: 20),

              Column(
                children: [
                  Text(
                    'You found them all!',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Great job, detective!',
                    style: TextStyle(fontSize: 18, color: Colors.green),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Confetti Particle
class _ConfettiParticle {
  final double x = Random().nextDouble();
  final double speed = 0.5 + Random().nextDouble() * 0.5;
  final Color color = [
    Colors.red,
    Colors.blue,
    Colors.yellow,
    Colors.green,
    Colors.purple,
    Colors.orange,
  ][Random().nextInt(6)];
  final double size = 5 + Random().nextDouble() * 5;
  final double rotation = Random().nextDouble() * 360;
}

// Confetti Painter
class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final y = (progress * particle.speed * size.height) % size.height;
      final paint = Paint()
        ..color = particle.color
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(particle.x * size.width, y);
      canvas.rotate(particle.rotation + progress * 2 * 3.14159);

      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: particle.size,
        height: particle.size * 0.6,
      );
      canvas.drawRect(rect, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => true;
}

// Transition Screen Widget
class _TransitionScreen extends StatelessWidget {
  final TransitionState state;

  const _TransitionScreen({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.face, size: 80, color: Colors.blue),
                Text('🔍', style: TextStyle(fontSize: 30)),
              ],
            ),
          ),
          SizedBox(height: 40),
          Text(
            state.audioFeedback?.text ?? "Now let's learn S words!",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < 3; i++)
                TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 500 + (i * 200)),
                  tween: Tween(begin: 0, end: 1),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.arrow_forward,
                          size: 32,
                          color: Colors.green,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
