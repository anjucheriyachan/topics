import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import '../bloc/speech_practice_bloc.dart';
import '../models/speech_practice_event.dart';
import '../../../shared/widgets/topic_list_screen.dart';

class ListenModeScreen extends StatefulWidget {
  const ListenModeScreen({super.key});

  @override
  State<ListenModeScreen> createState() => _ListenModeScreenState();
}

class _ListenModeScreenState extends State<ListenModeScreen> {
  late AudioPlayer _audioPlayer;
  bool _hasPlayedAudio = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _playListenModeAudio();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playListenModeAudio() async {
    if (_hasPlayedAudio) return;

    try {
      // Play "That's okay! Let's listen to S words together!"
      await _audioPlayer.play(
        AssetSource('sounds/topic_8/intro/listen_mode.mp3'),
      );
      _hasPlayedAudio = true;
      await Future.delayed(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Error playing listen mode audio: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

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

        // Title with listen icon
        Text(
          'Listen Mode ',
          style: TextStyle(
            fontSize: isSmallScreen ? 24 : 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFB93A14),
            letterSpacing: 0.5,
          ),
        ),

        const SizedBox(height: 30),

        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Main character
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 25,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: const Icon(
                    Icons.headphones,
                    size: 100,
                    color: Color(0xFFB93A14),
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  'That\'s okay!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB93A14),
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Let\'s just LISTEN to S words!',
                  style: TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF524643),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 40),

                ElevatedButton.icon(
                  onPressed: () {
                    context.read<SpeechPracticeBloc>().add(
                      StartWordPracticeEvent(),
                    );
                  },
                  icon: const Icon(Icons.play_arrow, size: 26),
                  label: const Text(
                    'Start Listening',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8A65),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(240, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                    shadowColor: Colors.black.withOpacity(0.3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
