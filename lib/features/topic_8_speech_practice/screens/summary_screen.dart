import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/speech_practice_bloc.dart';
import '../models/speech_practice_state.dart';
import '../../../shared/widgets/topic_list_screen.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  bool _showColorMeaning = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SpeechPracticeBloc>().state;

    return Column(
      children: [
        // Header with back button
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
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
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Title: 📊 Today's Practice
                const Text(
                  '📊 Today\'s Practice',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB93A14),
                    letterSpacing: 0.5,
                  ),
                ),

                const SizedBox(height: 16),

                // Horizontal divider line
                Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        const Color(0xFFB93A14).withOpacity(0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                // Word results with emojis
                ...List.generate(state.words.length, (index) {
                  final starType = state.stars[index];
                  final word = state.words[index].word;

                  // Get star color and status text based on type
                  Color starColor;
                  String statusText;

                  switch (starType) {
                    case StarType.gold:
                      starColor = const Color(0xFFFFD700); // Gold
                      statusText = 'Perfect!';
                      break;
                    case StarType.green:
                      starColor = const Color(0xFF4CAF50); // Green
                      statusText = 'Unclear word!';
                      break;
                    case StarType.blue:
                      starColor = const Color(0xFF42A5F5); // Blue
                      statusText = 'Different Word';
                      break;
                    case StarType.red:
                      starColor = const Color(0xFFEF5350); // Red
                      statusText = 'No Sound Detected';
                      break;
                    case StarType.empty:
                      starColor = const Color(0xFFBDBDBD); // Gray
                      statusText = 'Unattempted';
                      break;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        // Star icon (tappable, colored)
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _showColorMeaning = !_showColorMeaning;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              starType == StarType.empty
                                  ? Icons.star_border
                                  : Icons.star,
                              color: starColor,
                              size: 32,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Word emoji and name
                        // Text(emoji, style: const TextStyle(fontSize: 24)),
                        // const SizedBox(width: 8),
                        Text(
                          '$word  -',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF524643),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Status text (no color name)
                        Expanded(
                          child: Text(
                            statusText,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF524643),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 16),

                // What the colors mean (shown when star is tapped)
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: _showColorMeaning
                      ? Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFB93A14).withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    ' What the star colors mean -',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF524643),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close, size: 16),
                                    onPressed: () {
                                      setState(() {
                                        _showColorMeaning = false;
                                      });
                                    },
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),

                              const Text(
                                '⭐ - Word Recognized!',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF524643),
                                  height: 1.6,
                                ),
                              ),
                              const Text(
                                '🟡 - Unclear Word',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF524643),
                                  height: 1.6,
                                ),
                              ),
                              const Text(
                                '🔵 - Different Word',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF524643),
                                  height: 1.6,
                                ),
                              ),
                              const Text(
                                '☆  - Unattempted',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF524643),
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                // Horizontal divider line
                Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        const Color(0xFFB93A14).withOpacity(0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Great job message
                // Container(
                //   padding: const EdgeInsets.all(8),
                //   decoration: BoxDecoration(
                //     color: const Color(0xFFE8F5E9),
                //     borderRadius: BorderRadius.circular(12),
                //   ),
                //   child:
                Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF2E7D32), // Dark green
                          Color(0xFF4CAF50), // Medium green
                          Color(0xFF66BB6A), // Light green
                        ],
                      ).createShader(bounds),
                      child: Text(
                        '💚 Great job today! \n Your child practiced speaking English!',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors
                              .white, // This will be overridden by gradient
                          height: 1.5,
                        ),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        const Color(0xFFB93A14).withOpacity(0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                //),
                const SizedBox(height: 20),
                // Practice at home section
                _buildPracticeAtHomeSection(state),

                const SizedBox(height: 20),

                // Say these words together
                _buildSayWordsTogetherSection(state),

                const SizedBox(height: 30),

                // Continue button
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      // Go back to topic list
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => const TopicListScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(200, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      elevation: 2,
                      shadowColor: Colors.black.withOpacity(0.2),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.check_circle, size: 24),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPracticeAtHomeSection(SpeechPracticeState state) {
    // Get all words with non-gold stars (green, blue, or red)
    final practiceWords = <String>[];
    for (int i = 0; i < state.stars.length; i++) {
      if (state.stars[i] == StarType.green ||
          state.stars[i] == StarType.blue ||
          state.stars[i] == StarType.red) {
        practiceWords.add(state.words[i].word);
      }
    }

    // If no practice words needed, show encouraging message
    if (practiceWords.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF9C4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Text('💡', style: TextStyle(fontSize: 24)),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'All words mastered! Keep practicing!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF524643),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Join words with commas
    final wordsText = practiceWords.join(', ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFFB93A14).withOpacity(0.3),
          width: 1,
        ),
        color: const Color(0xFFFFE4E1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Text('💡', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Practice at home: $wordsText',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF524643),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSayWordsTogetherSection(SpeechPracticeState state) {
    // Get all word names
    final allWords = state.words.map((w) => w.word).join(', ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFFB93A14).withOpacity(0.3),
          width: 1,
        ),
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Say these words together today :',

                maxLines: 2,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ' $allWords',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1976D2),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
