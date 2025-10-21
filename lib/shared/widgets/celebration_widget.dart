import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:lottie/lottie.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CelebrationWidget extends StatefulWidget {
  final Map<String, dynamic> chapterData;
  final VoidCallback onComplete;

  const CelebrationWidget({
    super.key,
    required this.onComplete,
    required this.chapterData,
  });

  @override
  State<CelebrationWidget> createState() => _CelebrationWidgetState();
}

class _CelebrationWidgetState extends State<CelebrationWidget>
    with TickerProviderStateMixin {
  late AnimationController _starsController;
  late AnimationController _lettersController;
  late AnimationController _arrowController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _showButton = false;

  // Finish audio files
  static const List<String> _finishAudios = [
    "finish/finish_1.mp3",
    "finish/finish_2.mp3",
    "finish/finish_3.mp3",
  ];

  @override
  void initState() {
    super.initState();

    _starsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _lettersController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _starsController.forward();
    _playCelebrationAudioSequence();
  }

  @override
  void dispose() {
    _starsController.dispose();
    _lettersController.dispose();
    _arrowController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playCelebrationAudioSequence() async {
    try {
      // Step 1: Play finish_1.mp3
      await _audioPlayer.play(AssetSource('sounds/${_finishAudios[0]}'));
      // Wait for finish_1 to complete (estimate ~2 seconds)
      await Future.delayed(const Duration(milliseconds: 2500));

      // Step 2: Play finish_2.mp3
      await _audioPlayer.play(AssetSource('sounds/${_finishAudios[1]}'));
      // Wait for finish_2 to complete (estimate ~2 seconds)
      await Future.delayed(const Duration(milliseconds: 2500));

      // Step 3: Show button and play finish_3.mp3
      if (mounted) {
        setState(() {
          _showButton = true;
        });
        // Stop the letters animation when button appears
        _lettersController.stop();
        // Play finish_3.mp3 when button appears
        await _audioPlayer.play(AssetSource('sounds/${_finishAudios[2]}'));
      }
    } catch (e) {
      print('Error playing celebration audio sequence: $e');
    }
  }

  Future<void> _handleButtonPress() async {
    try {
      // Play transition whoosh sound
      await _audioPlayer.play(AssetSource('sounds/transition_whoosh.mp3'));

      // Wait for transition sound to complete before transitioning
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      print('Error playing transition audio: $e');
    }

    // Transition to next screen
    if (mounted) {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttonText =
        widget.chapterData['buttonText'] as String? ??
        "Now let's learn S words";

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/yellowBackGround.webp'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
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
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(
                    'assets/images/apty_lens.webp',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Amazing Detective!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB93A14),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                AnimatedBuilder(
                  animation: _starsController,
                  builder: (context, child) {
                    final allComplete = _starsController.value >= 1.0;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(6, (index) {
                        final delay = index * 0.15;
                        final progress = (_starsController.value - delay).clamp(
                          0.0,
                          1.0,
                        );

                        return Opacity(
                          opacity: allComplete
                              ? 1.0
                              : (progress > 0 ? progress : 0.0),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: SvgPicture.asset(
                              'assets/images/star_color.svg',
                              width: 30,
                              height: 30,
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
                const SizedBox(height: 50),
                AnimatedBuilder(
                  animation: _lettersController,
                  builder: (context, child) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (pairIndex) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Transform.translate(
                                  offset: Offset(
                                    0,
                                    _showButton
                                        ? 0.0 // Align in straight line when button appears
                                        : math.sin(
                                                _lettersController.value *
                                                        2 *
                                                        math.pi +
                                                    pairIndex * 0.5,
                                              ) *
                                              10,
                                  ),
                                  child: Container(
                                    width: 55,
                                    height: 55,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFFFD700),
                                        width: 3,
                                      ),
                                      color: Colors.white,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      (widget.chapterData['targetWords'] !=
                                                  null &&
                                              widget.chapterData['targetWords']
                                                  is List &&
                                              (widget.chapterData['targetWords']
                                                      as List)
                                                  .isNotEmpty)
                                          ? (widget.chapterData['targetWords'][0]
                                                    as String)
                                                .toUpperCase()
                                          : 'S',
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFFFD700),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Transform.translate(
                                  offset: Offset(
                                    0,
                                    math.sin(
                                          _lettersController.value *
                                                  2 *
                                                  math.pi +
                                              pairIndex * 0.5 +
                                              0.2,
                                        ) *
                                        10,
                                  ),
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFFFD700),
                                        width: 3,
                                      ),
                                      color: Colors.white,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      (widget.chapterData['targetWords'] !=
                                                  null &&
                                              widget.chapterData['targetWords']
                                                  is List &&
                                              (widget.chapterData['targetWords']
                                                      as List)
                                                  .isNotEmpty)
                                          ? (widget.chapterData['targetWords'][0]
                                                    as String)
                                                .toLowerCase()
                                          : 's',
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFFFD700),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),
                SizedBox(
                  height: 150,
                  child: Image.asset(
                    'assets/images/happy.webp',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 30),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'You found them all!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB93A14),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 40),
                // Button (always reserves space, animates in when _showButton is true)
                Center(
                  child: IgnorePointer(
                    ignoring: !_showButton,
                    child: AnimatedScale(
                      scale: _showButton ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.elasticOut,
                      child: AnimatedOpacity(
                        opacity: _showButton ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 400),
                        child: GestureDetector(
                          onTap: _handleButtonPress,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 30,
                              vertical: 15,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF8A65),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  buttonText,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                AnimatedBuilder(
                                  animation: _arrowController,
                                  builder: (context, child) {
                                    return Transform.translate(
                                      offset: Offset(
                                        _arrowController.value * 10,
                                        0,
                                      ),
                                      child: const Icon(
                                        Icons.arrow_forward_ios_outlined,
                                        color: Colors.white,
                                        size: 28,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
          Center(
            child: SizedBox(
              height: 500,
              child: Lottie.asset(
                'assets/images/celebrations.json',
                repeat: !_showButton, // Stop repeating when button appears
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
