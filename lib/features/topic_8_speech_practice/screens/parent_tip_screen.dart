import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/speech_practice_bloc.dart';
import '../models/speech_practice_event.dart';
import '../widgets/parent_tip_widget.dart';
import '../services/microphone_permission_service.dart';
import '../../../shared/widgets/topic_list_screen.dart';

class ParentTipScreen extends StatefulWidget {
  const ParentTipScreen({super.key});

  @override
  State<ParentTipScreen> createState() => _ParentTipScreenState();
}

class _ParentTipScreenState extends State<ParentTipScreen> {
  bool _isCheckingPermission = false;

  Future<void> _handleStartSpeaking() async {
    setState(() {
      _isCheckingPermission = true;
    });

    // Check if permission is already granted
    final hasPermission = await MicrophonePermissionService.hasPermission();

    if (hasPermission) {
      // Permission granted, start speaking mode
      if (mounted) {
        context.read<SpeechPracticeBloc>().add(StartSpeakingModeEvent());
      }
      setState(() {
        _isCheckingPermission = false;
      });
      return;
    }

    // Request permission
    final granted = await MicrophonePermissionService.requestPermission();

    if (!mounted) return;

    setState(() {
      _isCheckingPermission = false;
    });

    if (granted) {
      // Permission granted, start speaking mode
      context.read<SpeechPracticeBloc>().add(StartSpeakingModeEvent());
    } else {
      // Permission denied, show dialog and offer Listen Mode
      _showPermissionDeniedDialog();
    }
  }

  void _showVoiceRecognitionInfoDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Info icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF42A5F5).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.info_outline,
                  size: 32,
                  color: Color(0xFF42A5F5),
                ),
              ),

              const SizedBox(height: 16),

              // Title
              const Text(
                'About Voice Recognition',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB93A14),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Content
              const Text(
                'Voice tech may struggle with:\n'
                '• Different accents\n'
                '• Background noise\n'
                '• Soft voices\n\n'
                'Results show what the APP heard,\n'
                'not your child\'s ability! 🎯\n\n'
                'What matters: Your child is\n'
                'TRYING and PRACTICING! 💪\n\n'
                '💡 Tip: Say words together with\n'
                'them for confidence!',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF524643),
                  height: 1.5,
                ),
                textAlign: TextAlign.left,
              ),

              const SizedBox(height: 24),

              // Got It button
              ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF42A5F5),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(120, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Got It ✓',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPermissionDeniedDialog() {
    // Capture the bloc before showing dialog
    final bloc = context.read<SpeechPracticeBloc>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Microphone icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFB93A14).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mic_off,
                  size: 40,
                  color: Color(0xFFB93A14),
                ),
              ),

              const SizedBox(height: 20),

              // Title
              const Text(
                'Microphone Access',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB93A14),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Message
              const Text(
                'To practice speaking S words, we need access to your microphone.',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF524643),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              const Text(
                'Would you like to try Listen Mode instead?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF524643),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              // Try Listen Mode Button (Primary)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  // Automatically start Listen Mode
                  bloc.add(StartListenModeEvent());
                },
                icon: const Icon(Icons.headphones, size: 22),
                label: const Text(
                  'Try Listen Mode',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8A65),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(27),
                  ),
                  elevation: 0,
                ),
              ),

              const SizedBox(height: 12),

              // Open Settings Button (Secondary)
              OutlinedButton.icon(
                onPressed: () async {
                  Navigator.of(dialogContext).pop();
                  // Open app settings
                  await MicrophonePermissionService.openSettings();
                },
                icon: const Icon(Icons.settings, size: 20),
                label: const Text(
                  'Open Settings',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF524643),
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(color: Color(0xFF524643), width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
              child: const Icon(Icons.mic, size: 40, color: Color(0xFFB93A14)),
            ),
            const SizedBox(width: 12),
            Text(
              'Say S Words! ',
              style: TextStyle(
                fontSize: isSmallScreen ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFB93A14),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),

        const SizedBox(height: 30),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Main character
                const SizedBox(height: 30),

                const Text(
                  'Let\'s practice S words!',
                  style: TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF524643),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                const Text(
                  '📢 Speech Practice Activity',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF524643),
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30),

                ParentTipBox(onWhyPressed: _showVoiceRecognitionInfoDialog),

                const SizedBox(height: 40),

                // Start Speaking Button
                ElevatedButton.icon(
                  onPressed: _isCheckingPermission
                      ? null
                      : _handleStartSpeaking,
                  icon: _isCheckingPermission
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Icon(Icons.mic, size: 26),
                  label: Text(
                    _isCheckingPermission ? 'Checking...' : 'Start Speaking',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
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

                const SizedBox(height: 20),

                // Listen Mode Button
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<SpeechPracticeBloc>().add(
                      StartListenModeEvent(),
                    );
                  },
                  icon: const Icon(Icons.headphones, size: 20),
                  label: const Text(
                    'Listen Mode Instead',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.9),
                    foregroundColor: const Color(0xFF524643),
                    minimumSize: const Size(200, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 0,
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
}
