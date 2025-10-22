import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/topic_4_say_s/screens/say_s_screen.dart';
import '../../features/topic_6_s_detective/models/data.dart';
import '../../features/topic_6_s_detective/screens/s_detective_screen.dart';
import '../../features/topic_8_speech_practice/screens/speech_practice_screen.dart';
import '../../features/topic_8_speech_practice/bloc/speech_practice_bloc.dart';
import '../../features/topic_8_speech_practice/bloc/STT/STTBloc/sttbloc_bloc.dart';
import '../../features/topic_8_speech_practice/repositories/stt_repository.dart';

class TopicListScreen extends StatelessWidget {
  const TopicListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/yellowBackGround.webp'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Top bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, size: 20),
                        color: const Color(0xFF524643),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      const Text(
                        'Letter Learning',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB93A14),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.home, size: 24),
                        color: const Color(0xFF524643),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),

                // Main content
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // Welcome section
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Apty character
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 15,
                                    spreadRadius: 3,
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(15),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/apty_lens.webp',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Choose Your Adventure!',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB93A14),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Pick a topic to start learning',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF524643),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Topic cards
                      Column(
                        children: [
                          _buildTopicCard(
                            context: context,
                            title: 'Topic 4: Say S',
                            subtitle: 'Practice the S Sound!',
                            description:
                                'Learn to say "Sss" with video guidance and practice!',
                            icon: Icons.record_voice_over,
                            color: const Color(0xFF9333EA),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SaySScreen(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          _buildTopicCard(
                            context: context,
                            title: 'Topic 6: Letter S',
                            subtitle: 'S Detective Adventure',
                            description:
                                'Find all the S letters in this fun detective game!',
                            icon: Icons.search,
                            color: const Color(0xFFFF8A65),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SDetectiveScreen(
                                    chapterData: SDetectiveChapterData.fromMap(
                                      sDetectiveChapterData,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          _buildTopicCard(
                            context: context,
                            title: 'Topic 8: Speech Practice',
                            subtitle: 'Say S Words!',
                            description:
                                'Practice speaking S words with voice recognition!',
                            icon: Icons.mic,
                            color: const Color(0xFF9C27B0),
                            onTap: () {
                              // Create repository and blocs for Topic 8
                              final sttRepository = SttRepository();
                              final sttBloc = STTBloc(sttRepository);

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MultiBlocProvider(
                                    providers: [
                                      BlocProvider<STTBloc>.value(
                                        value: sttBloc,
                                      ),
                                      BlocProvider<SpeechPracticeBloc>(
                                        create: (context) => SpeechPracticeBloc(
                                          sttBloc: sttBloc,
                                        ),
                                      ),
                                    ],
                                    child: const SpeechPracticeScreen(),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20), // Extra padding at bottom
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopicCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
          border: Border.all(color: color.withOpacity(0.3), width: 2),
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: color, width: 2),
              ),
              child: Icon(icon, size: 40, color: color),
            ),
            const SizedBox(width: 20),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF524643),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF524643),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            // Arrow
            Icon(Icons.arrow_forward_ios, color: color, size: 20),
          ],
        ),
      ),
    );
  }
}
