import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../bloc/say_s_bloc.dart';
import '../bloc/say_s_event.dart';
import '../bloc/say_s_state.dart';
import '../models/say_s_models.dart';
import '../widgets/progress_circles_widget.dart';

class PracticeRoundsScreen extends StatefulWidget {
  const PracticeRoundsScreen({super.key});

  @override
  State<PracticeRoundsScreen> createState() => _PracticeRoundsScreenState();
}

class _PracticeRoundsScreenState extends State<PracticeRoundsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _showGif = false;

  @override
  void initState() {
    super.initState();
    // Pulsing animation for the button
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final responsivePadding = screenWidth * 0.05; // 5% of screen width

    return BlocBuilder<SaySBloc, SaySState>(
      builder: (context, state) {
        // Full screen watch phase
        if (state.phase == RoundPhase.watch) {
          return _buildWatchPhase(state, screenWidth, screenHeight);
        }

        // Normal layout for other phases
        return Stack(
          children: [
            // Background - ensure full screen coverage
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/yellowBackGround.webp'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(responsivePadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Progress circles at top (hidden during feedback)
                        if (state.phase != RoundPhase.feedback)
                          ProgressCircles(
                            completedRounds: state.completedRounds,
                            animatingIndex: null,
                            currentRound: state.currentRound,
                          ),

                        // Flexible spacer to center content
                        const Spacer(),

                        // Main content centered (show during both try and feedback phases)
                        if (state.phase == RoundPhase.tryIt ||
                            state.phase == RoundPhase.feedback)
                          _buildTryPhase(
                            context,
                            state,
                            screenWidth,
                            screenHeight,
                          ),

                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Black overlay with 70% opacity during feedback phase
            if (state.phase == RoundPhase.feedback)
              Positioned.fill(
                child: Container(color: Colors.black.withOpacity(0.7)),
              ),

            // Trial progress over black overlay when in feedback phase
            if (state.phase == RoundPhase.feedback)
              Positioned(
                top: screenHeight * 0.1, // Position at top
                left: 0,
                right: 0,
                child: ProgressCircles(
                  completedRounds: state.completedRounds,
                  animatingIndex:
                      state.currentRound - 1, // Animate the current trial
                  currentRound: state.currentRound,
                ),
              ),

            // Feedback overlay over black overlay
            if (state.phase == RoundPhase.feedback)
              Center(
                child: _buildFeedbackOverlay(state, screenWidth, screenHeight),
              ),
          ],
        );
      },
    );
  }

  Widget _buildWatchPhase(
    SaySState state,
    double screenWidth,
    double screenHeight,
  ) {
    final responsivePadding = screenWidth * 0.05;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Full screen GIF background
        Container(
          color: Colors.white,
          child: const Image(
            image: AssetImage('assets/images/Sound_S.gif'),
            fit: BoxFit.cover,
          ),
        ),

        // Stars overlay
        //  Positioned.fill(child: _buildStarsOverlay()),

        // Progress circles on top
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(responsivePadding),
            child: Align(
              alignment: Alignment.topCenter,
              child: ProgressCircles(
                completedRounds: state.completedRounds,
                animatingIndex: null,
                currentRound: state.currentRound,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTryPhase(
    BuildContext context,
    SaySState state,
    double screenWidth,
    double screenHeight,
  ) {
    // Responsive sizing based on screen dimensions
    final characterSize = (screenWidth * 0.55).clamp(
      220.0,
      280.0,
    ); // 55% of width, clamped
    final imageSize = characterSize * 0.9;
    final containerPadding = characterSize * 0.045;
    final titleFontSize = (screenWidth * 0.06).clamp(20.0, 28.0);
    final aptySize = (screenWidth * 0.3).clamp(50.0, 70.0);
    final buttonFontSize = (screenWidth * 0.045).clamp(16.0, 20.0);
    final hintFontSize = (screenWidth * 0.04).clamp(14.0, 18.0);
    final verticalSpacing = screenHeight * 0.02;
    final titleSpacing = screenHeight * 0.08;

    return Column(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _showGif = true;
            });

            // Play watch_sss.mp3 audio
            context.read<SaySBloc>().add(PlayWatchAudio());

            // Show GIF for 3 seconds, then back to image
            Future.delayed(const Duration(seconds: 3), () {
              if (mounted) {
                setState(() {
                  _showGif = false;
                });
              }
            });
          },
          child: Container(
            width: characterSize,
            height: characterSize,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 25,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: EdgeInsets.all(containerPadding),
            child: ClipOval(
              child: Image(
                image: AssetImage(
                  _showGif
                      ? 'assets/images/Sound_S.gif'
                      : 'assets/images/S_mouth.png',
                ),
                width: imageSize,
                height: imageSize,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        SizedBox(height: titleSpacing),
        Text(
          'Now you try! Say Sss!',
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFB93A14), // Dark Red from palette
            letterSpacing: 0.5,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: titleSpacing),
        // Person speaking icon
        SvgPicture.asset(
          'assets/images/speaking_mouth.svg',
          width: aptySize,
          height: aptySize,
          colorFilter: const ColorFilter.mode(
            Color(0xFFFF8A65), // Primary Orange
            BlendMode.srcIn,
          ),
        ),
        SizedBox(height: verticalSpacing * 3),

        // Show button/hint only during try phase, not during feedback
        if (state.phase == RoundPhase.tryIt)
          SizedBox(
            height: screenHeight * 0.08, // Fixed height to maintain alignment
            child: state.showTryButton
                ? AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale:
                            1.0 + (_pulseController.value * 0.1), // Pulse 10%
                        child: ElevatedButton(
                          onPressed: () {
                            context.read<SaySBloc>().add(TryCompleted());
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFFFF8A65,
                            ), // Primary Orange
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.08,
                              vertical: screenHeight * 0.02,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'I tried it! ✓',
                            style: TextStyle(
                              fontSize: buttonFontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : Center(
                    child: Text(
                      'Try saying "Sss"...',
                      style: TextStyle(
                        color: const Color(0xFF524643).withOpacity(0.6),
                        fontSize: hintFontSize,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
          ),
        SizedBox(height: verticalSpacing),
      ],
    );
  }

  Widget _buildFeedbackOverlay(
    SaySState state,
    double screenWidth,
    double screenHeight,
  ) {
    final feedbackMessages = ['Good!', 'Great!', 'You did it!'];

    // Responsive sizing for overlay
    final feedbackFontSize = (screenWidth * 0.06).clamp(24.0, 32.0);
    final thumbEmojiSize = (screenWidth * 0.3).clamp(40.0, 60.0);
    final verticalSpacing = screenHeight * 0.015;

    return Container(
      width: 200,
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            feedbackMessages[state.currentRound - 1],
            style: TextStyle(
              fontSize: feedbackFontSize,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF4CAF50), // Success Green
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: verticalSpacing),
          Text('👍', style: TextStyle(fontSize: thumbEmojiSize)),
        ],
      ),
    );
  }
}
