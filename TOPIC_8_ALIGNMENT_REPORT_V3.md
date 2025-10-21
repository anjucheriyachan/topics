# Topic 8 - Alignment Report: Script V3.0 vs Current Implementation

**Date:** October 17, 2025  
**Status:** CRITICAL MISALIGNMENTS IDENTIFIED

---

## 🚨 CRITICAL DIFFERENCES

### 1. **NUMBER OF WORDS** ⚠️ MAJOR ISSUE
- **Current Implementation:** 5 words (Sun, Snake, Star, Smile, Soup)
- **Script V3.0:** 3 words (Sun, Snake, Sand)
- **Impact:** HIGH - Affects entire flow, timing, and pedagogy
- **Action Required:** Reduce from 5 to 3 words

### 2. **STAR RATING SYSTEM** ⚠️ MAJOR ISSUE
- **Current Implementation:** 2-tier system
  - GOLD ⭐ = Word recognized perfectly
  - GREEN 🟢 = Sound detected but not perfect
- **Script V3.0:** 3-tier system
  - GOLD ⭐ (#FFD700) = 50%+ confidence match
  - YELLOW 🟡 (#FFC107) = 20-49% confidence, has /s/ sound
  - BLUE 🔵 (#42A5F5) = Different word or no /s/ sound
- **Impact:** HIGH - Changes entire feedback philosophy
- **Action Required:** Add YELLOW and BLUE tiers, update all logic

### 3. **RECOGNITION CRITERIA** ⚠️ MAJOR ISSUE
- **Current Implementation:** Random 50/50 (GOLD vs GREEN)
  ```dart
  bool wordRecognized = Random().nextBool();
  ```
- **Script V3.0:** ESL-optimized phoneme matching
  - Flexible acceptance patterns (e.g., "Sun" accepts "Suhn", "San", "Sahn")
  - Confidence thresholds: GOLD (50%+), YELLOW (20-49%), BLUE (<20%)
  - Specific phoneme analysis for ESL learners
- **Impact:** CRITICAL - Current system doesn't actually recognize speech
- **Action Required:** Implement real speech recognition API integration

### 4. **AUDIO FILES** ⚠️ MODERATE ISSUE

#### Current Structure (5 words):
```
topic_8/
├── intro/
│   ├── opening.mp3
│   ├── press_mic.mp3
│   └── listen_mode.mp3
├── word_intros/
│   ├── say_sun.mp3
│   ├── say_snake.mp3
│   ├── say_star.mp3
│   ├── say_smile.mp3
│   └── say_soup.mp3
├── success/
│   ├── sun_good.mp3
│   ├── snake_good.mp3
│   ├── star_good.mp3
│   ├── smile_good.mp3
│   └── soup_good.mp3
├── fail/
│   └── good_try.mp3
└── finish/
    ├── achievement.mp3
    └── transition.mp3
```

#### Script V3.0 Requirements (3 words, 15 files):
```
topic_8/
├── opening_1.mp3           # "Let's practice S words!" (1.5s)
├── opening_2.mp3           # "Press the mic and say the word!" (2s)
├── listen_mode.mp3         # "Let's listen together!" (1.5s)
├── word_sun.mp3            # "Sun!" (0.5s)
├── word_snake.mp3          # "Snake!" (0.5s)
├── word_sand.mp3           # "Sand!" (0.5s)
├── feedback_great.mp3      # "Great!" (0.5s) - for GOLD & YELLOW
├── feedback_tried.mp3      # "You tried!" (0.8s) - for BLUE & retry
├── achievement.mp3         # "Wonderful! You practiced S words!" (2.5s)
├── transition.mp3          # "Now let's play a listening game!" (2s)
├── sfx_ding.mp3           # Sound detected feedback (0.2s)
├── sfx_boop.mp3           # No sound feedback (0.3s)
├── sfx_gold.mp3           # GOLD star chime (0.5s)
├── sfx_other.mp3          # YELLOW/BLUE star chime (0.4s)
└── sfx_achievement.mp3    # Achievement music (3s)
```

**Missing Files:** 
- Individual word prompts (current uses "Say Sun!", need just "Sun!")
- Separate feedback files for different scenarios
- Sound effect files (ding, boop, chimes)

### 5. **TIMING** ⚠️ MODERATE ISSUE
- **Current Implementation:** Not optimized for specific duration
  - Opening screen: ~5s audio + user-paced
  - Each word: Variable (depends on recording duration up to 8s)
  - Achievement: 8s
  - Total: ~60-80 seconds for 5 words
- **Script V3.0:** Precise timing
  - Opening: 5 seconds (fixed)
  - Each word: 8-10 seconds (1s intro + attempts + recognition)
  - Achievement: 10 seconds
  - Transition: 3 seconds
  - **Total: 40-48 seconds for 3 words**
- **Impact:** MODERATE - Affects pacing and user experience
- **Action Required:** Optimize timing to meet 40-48s target

### 6. **VISUAL FEEDBACK** ⚠️ MODERATE ISSUE

#### Current Implementation:
- Simple icon/emoji display
- Basic star animations
- No character states

#### Script V3.0 Requirements:
- **Apty Character with 14 animation states:**
  1. Holding microphone (opening)
  2. Pointing forward (teaching)
  3. Celebrating/jumping
  4. Dancing/clapping
  5. Victory pose
  6. Neutral smiling 😊
  7. Listening (ear highlighted) 👂
  8. Thinking 🤔
  9. Excited 🎉
  10. Encouraging (thumbs up) 👍
  11. Teaching (pointing) 👉
  12. Concerned (hand to ear) 😟
  13. Beckoning 💪
  14. With headphones 🎧

- **Microphone button with 7 states:**
  1. Ready (Gray, pulsing)
  2. Pressed (Blue, glowing)
  3. Recording (Blue + sound waves + timer)
  4. Processing (Spinner)
  5. Sound detected (GREEN glow + ripple)
  6. No sound (RED pulse)
  7. Retry (20% larger, animated pulse)

- **Progress tracking:**
  - "1 of 3", "2 of 3", "3 of 3" with color-coded dots
  - Stars show colors immediately (not just filled/empty)

**Impact:** MODERATE - Current UI is simpler but less engaging  
**Action Required:** Enhance visual feedback system

### 7. **RETRY LOGIC** ⚠️ MODERATE ISSUE

#### Current Implementation:
```
Attempt 1 (no sound) → Play boop → Allow retry
Attempt 2 (no sound) → "Let's try the next word!" → Next word
Max attempts: 2
No fallback to Listen Mode for individual words
```

#### Script V3.0:
```
Attempt 1 (no sound) → Audio #8 "You tried!" + retry prompt → Attempt 2
Attempt 2 (no sound) → Graceful fallback to Listen Mode for THIS WORD
  - Apty transforms to listening mode (headphones)
  - Plays word audio clearly
  - Gives BLUE star (participation credit)
  - Resumes speaking mode for next word
```

**Key Differences:**
- Script V3.0 has individual word Listen Mode fallback
- More encouraging messaging ("You tried!" vs generic boop)
- Visual transformation (Apty with headphones)
- Always gives participation credit (BLUE star)

**Impact:** MODERATE - Affects engagement and inclusivity  
**Action Required:** Implement per-word Listen Mode fallback

---

## 📋 DETAILED COMPARISON TABLE

| Feature | Current | Script V3.0 | Status |
|---------|---------|-------------|--------|
| **Words** | 5 (Sun, Snake, Star, Smile, Soup) | 3 (Sun, Snake, Sand) | ❌ MISMATCH |
| **Star System** | 2-tier (GOLD, GREEN) | 3-tier (GOLD, YELLOW, BLUE) | ❌ MISMATCH |
| **Recognition** | Random 50/50 | ESL phoneme matching | ❌ CRITICAL |
| **Audio Files** | 21 files (5 words) | 15 files (3 words) | ⚠️ NEEDS UPDATE |
| **Total Duration** | 60-80s | 40-48s | ⚠️ NEEDS OPTIMIZATION |
| **Apty States** | Basic/None | 14 states | ⚠️ MISSING |
| **Mic Button States** | Basic | 7 states | ⚠️ MISSING |
| **Progress Display** | Basic stars | "X of 3" + colored dots | ⚠️ INCOMPLETE |
| **Retry Logic** | 2 attempts → skip | 2 attempts → Listen Mode fallback | ❌ DIFFERENT |
| **Listen Mode** | Pre-activity choice only | Per-word fallback | ⚠️ MISSING |
| **Parent Coaching** | None during activity | Real-time tips when needed | ⚠️ MISSING |
| **ESL Optimization** | None | Extensive phoneme flexibility | ❌ CRITICAL |
| **Celebration** | Basic confetti | Detailed with performance-based messages | ⚠️ INCOMPLETE |

---

## 🎯 REQUIRED CHANGES - PRIORITY ORDER

### PRIORITY 1: CRITICAL (Must Fix)

#### 1.1 Update Word List
**File:** `lib/features/topic_8_speech_practice/models/speech_practice_state.dart`
```dart
// BEFORE (lines 83-89):
final words = [
  const WordModel(word: 'Sun', emoji: '🌞'),
  const WordModel(word: 'Snake', emoji: '🐍'),
  const WordModel(word: 'Star', emoji: '⭐'),
  const WordModel(word: 'Smile', emoji: '😊'),
  const WordModel(word: 'Soup', emoji: '🍲'),
];

// AFTER:
final words = [
  const WordModel(word: 'Sun', emoji: '☀️'),
  const WordModel(word: 'Snake', emoji: '🐍'),
  const WordModel(word: 'Sand', emoji: '🏖️'),
];

// Also update:
stars: List.filled(5, StarType.empty),  // Change to 3
```

#### 1.2 Implement 3-Tier Star System
**File:** `lib/features/topic_8_speech_practice/models/speech_practice_state.dart`
```dart
// BEFORE:
enum StarType { empty, gold, green }

// AFTER:
enum StarType { empty, gold, yellow, blue }
```

**Update all references throughout codebase:**
- `speech_practice_bloc.dart` - recognition logic
- `stars_display_widget.dart` - visual rendering
- `summary_screen.dart` - results display
- `achievement_screen.dart` - celebration logic

#### 1.3 Implement Real Speech Recognition
**File:** `lib/features/topic_8_speech_practice/bloc/speech_practice_bloc.dart`

**Current code (lines 260-268):**
```dart
// Simulate processing delay
await Future.delayed(const Duration(seconds: 1));

// Determine recognition quality for ALL words
// 50% chance for GOLD (clear/detected), 50% for GREEN (unclear/different)
bool wordRecognized = Random().nextBool();

add(
  ProcessSpeechEvent(soundDetected: true, wordRecognized: wordRecognized),
);
```

**Replace with:**
```dart
// Simulate processing delay
await Future.delayed(const Duration(seconds: 1));

// Get current word for matching
final targetWord = state.currentWord.word.toLowerCase();

// Call speech recognition API (or mock with ESL patterns)
final recognitionResult = await _recognizeSpeech(targetWord);

add(
  ProcessSpeechEvent(
    soundDetected: true,
    recognitionQuality: recognitionResult.quality, // GOLD/YELLOW/BLUE
    confidence: recognitionResult.confidence,
  ),
);
```

**Add ESL-optimized recognition method:**
```dart
Future<RecognitionResult> _recognizeSpeech(String targetWord) async {
  // TODO: Integrate with SpeechSuper or Google Speech-to-Text API
  
  // For now, simulate with pattern matching:
  // In production, this would analyze the audio file
  
  // Mock implementation that simulates ESL patterns
  final random = Random();
  final confidence = random.nextDouble();
  
  RecognitionQuality quality;
  
  if (confidence >= 0.50) {
    quality = RecognitionQuality.gold;
  } else if (confidence >= 0.20) {
    quality = RecognitionQuality.yellow;
  } else {
    quality = RecognitionQuality.blue;
  }
  
  return RecognitionResult(
    quality: quality,
    confidence: confidence,
    transcript: targetWord, // Mock transcript
  );
}

class RecognitionResult {
  final RecognitionQuality quality;
  final double confidence;
  final String transcript;
  
  RecognitionResult({
    required this.quality,
    required this.confidence,
    required this.transcript,
  });
}
```

**Update ProcessSpeechEvent:**
```dart
// BEFORE:
class ProcessSpeechEvent extends SpeechPracticeEvent {
  final bool soundDetected;
  final bool wordRecognized;

  ProcessSpeechEvent({
    required this.soundDetected,
    this.wordRecognized = false,
  });
}

// AFTER:
class ProcessSpeechEvent extends SpeechPracticeEvent {
  final bool soundDetected;
  final RecognitionQuality recognitionQuality;
  final double confidence;

  ProcessSpeechEvent({
    required this.soundDetected,
    required this.recognitionQuality,
    this.confidence = 0.0,
  });
}
```

**Update _onProcessSpeech method (lines 305-362):**
```dart
Future<void> _onProcessSpeech(
  ProcessSpeechEvent event,
  Emitter<SpeechPracticeState> emit,
) async {
  final updatedStars = List<StarType>.from(state.stars);
  final wordName = state.currentWord.word;

  switch (event.recognitionQuality) {
    case RecognitionQuality.gold:
      // GOLD star - word recognized (50%+ confidence)
      updatedStars[state.currentWordIndex] = StarType.gold;
      emit(
        state.copyWith(
          phase: GamePhase.result,
          stars: updatedStars,
          feedbackText: '✨ $wordName! ✨',
          recognitionQuality: RecognitionQuality.gold,
        ),
      );

      // Play feedback audio: "Great!"
      await _playAudio('feedback_great.mp3', durationMs: 500);
      
      // Play celebration chime
      await _playAudio('sfx_gold.mp3', durationMs: 500);

      // Wait for GOLD animation sequence (3.5s total)
      await Future.delayed(const Duration(milliseconds: 3500));
      break;

    case RecognitionQuality.yellow:
      // YELLOW star - good try (20-49% confidence, has /s/ sound)
      updatedStars[state.currentWordIndex] = StarType.yellow;
      emit(
        state.copyWith(
          phase: GamePhase.result,
          stars: updatedStars,
          feedbackText: 'Good try! ✓',
          recognitionQuality: RecognitionQuality.yellow,
        ),
      );

      // Play feedback audio: "Great!" (same as GOLD)
      await _playAudio('feedback_great.mp3', durationMs: 500);
      
      // Play soft chime
      await _playAudio('sfx_other.mp3', durationMs: 400);

      // Wait for YELLOW feedback (1.5s total)
      await Future.delayed(const Duration(milliseconds: 1500));
      break;

    case RecognitionQuality.blue:
      // BLUE star - different word or no /s/ sound
      updatedStars[state.currentWordIndex] = StarType.blue;
      emit(
        state.copyWith(
          phase: GamePhase.result,
          stars: updatedStars,
          feedbackText: 'This is $wordName!',
          recognitionQuality: RecognitionQuality.blue,
        ),
      );

      // Play feedback audio: "You tried!"
      await _playAudio('feedback_tried.mp3', durationMs: 800);
      
      // Play soft chime
      await _playAudio('sfx_other.mp3', durationMs: 400);

      // Wait for BLUE feedback (1.5s total)
      await Future.delayed(const Duration(milliseconds: 1500));
      break;

    case RecognitionQuality.none:
      // Should not reach here
      break;
  }

  // Check if all words complete
  if (state.currentWordIndex >= 2) { // Changed from 4 to 2 (3 words, 0-indexed)
    emit(state.copyWith(phase: GamePhase.achievement));
  } else {
    // Small delay before moving to next word
    await Future.delayed(const Duration(milliseconds: 300));
    add(NextWordEvent());
  }
}
```

### PRIORITY 2: HIGH (Should Fix)

#### 2.1 Update Audio Files
**Action:** Create/rename audio files to match script structure

**Files to Create:**
1. `assets/sounds/topic_8/opening_1.mp3` - "Let's practice S words!" (1.5s)
2. `assets/sounds/topic_8/opening_2.mp3` - "Press the mic and say the word!" (2s)
3. `assets/sounds/topic_8/listen_mode.mp3` - "Let's listen together!" (1.5s)
4. `assets/sounds/topic_8/word_sun.mp3` - "Sun!" (0.5s)
5. `assets/sounds/topic_8/word_snake.mp3` - "Snake!" (0.5s)
6. `assets/sounds/topic_8/word_sand.mp3` - "Sand!" (0.5s)
7. `assets/sounds/topic_8/feedback_great.mp3` - "Great!" (0.5s)
8. `assets/sounds/topic_8/feedback_tried.mp3` - "You tried!" (0.8s)
9. `assets/sounds/topic_8/achievement.mp3` - "Wonderful! You practiced S words!" (2.5s)
10. `assets/sounds/topic_8/transition.mp3` - "Now let's play a listening game!" (2s)
11. `assets/sounds/topic_8/sfx_ding.mp3` - Sound detected (0.2s)
12. `assets/sounds/topic_8/sfx_boop.mp3` - No sound (0.3s)
13. `assets/sounds/topic_8/sfx_gold.mp3` - Gold star chime (0.5s)
14. `assets/sounds/topic_8/sfx_other.mp3` - Yellow/Blue star chime (0.4s)
15. `assets/sounds/topic_8/sfx_achievement.mp3` - Achievement music (3s)

**Files to Update:**
- Rename `intro/opening.mp3` → `opening_1.mp3`
- Rename `intro/press_mic.mp3` → `opening_2.mp3`
- Keep `intro/listen_mode.mp3` → `listen_mode.mp3`
- Rename `word_intros/say_sun.mp3` → `word_sun.mp3` (shorter version)
- Rename `word_intros/say_snake.mp3` → `word_snake.mp3` (shorter version)
- Create new `word_sand.mp3` (replacing say_star.mp3, say_smile.mp3, say_soup.mp3)
- Create `feedback_great.mp3` (new)
- Rename `fail/good_try.mp3` → `feedback_tried.mp3`
- Update `finish/achievement.mp3` with new script
- Keep `finish/transition.mp3`
- Delete `success/star_good.mp3`, `success/smile_good.mp3`, `success/soup_good.mp3`
- Update `success/sun_good.mp3`, `success/snake_good.mp3` (if still needed)

#### 2.2 Implement Per-Word Listen Mode Fallback
**File:** `lib/features/topic_8_speech_practice/bloc/speech_practice_bloc.dart`

**Update _onStopRecording method (lines 269-302):**
```dart
} else {
  // No sound detected - allow retry
  emit(
    state.copyWith(
      phase: GamePhase.noSound,
      hasSoundDetected: false,
      feedbackText: 'Try again!',
      attemptCount: state.attemptCount + 1,
    ),
  );

  // Play "you tried" audio
  await _playAudio('feedback_tried.mp3', durationMs: 800);

  // Play boop sound
  await _playAudio('sfx_boop.mp3', durationMs: 300);

  // Wait brief moment to show feedback
  await Future.delayed(const Duration(milliseconds: 500));

  // Check if max attempts reached (2 attempts)
  if (state.attemptCount >= 2) {
    // Max attempts - switch to Listen Mode for THIS WORD
    emit(state.copyWith(
      feedbackText: "That's okay! Let's listen!",
      phase: GamePhase.wordReady, // Stay on same word
    ));

    // Play "you tried" audio
    await _playAudio('feedback_tried.mp3', durationMs: 800);
    
    await Future.delayed(const Duration(milliseconds: 500));

    // Play word audio clearly
    final wordName = state.currentWord.word.toLowerCase();
    await _playAudio('word_$wordName.mp3', durationMs: 500);

    // Give BLUE star (participation credit)
    final updatedStars = List<StarType>.from(state.stars);
    updatedStars[state.currentWordIndex] = StarType.blue;
    emit(state.copyWith(
      stars: updatedStars,
      recognitionQuality: RecognitionQuality.blue,
    ));

    await Future.delayed(const Duration(milliseconds: 1500));

    // Move to next word
    add(NextWordEvent());
  } else {
    // Allow retry - clear feedback and return to ready state
    emit(state.copyWith(phase: GamePhase.wordReady, feedbackText: null));
  }
}
```

#### 2.3 Update Recognition Quality Enum
**File:** `lib/features/topic_8_speech_practice/models/speech_practice_state.dart`

```dart
// BEFORE:
enum RecognitionQuality { none, gold, green }

// AFTER:
enum RecognitionQuality { none, gold, yellow, blue }
```

### PRIORITY 3: MODERATE (Nice to Have)

#### 3.1 Add Apty Character States
**Create new file:** `lib/features/topic_8_speech_practice/models/apty_state.dart`

```dart
enum AptyState {
  holdingMic,       // Opening - full size
  pointingForward,  // Teaching - full size
  celebrating,      // Achievement - full size
  dancing,          // Achievement - full size
  victoryPose,      // Achievement - full size
  neutralSmile,     // Corner circle - during practice
  listening,        // Corner circle - recording
  thinking,         // Corner circle - processing
  excited,          // Corner circle - GOLD result
  encouraging,      // Corner circle - YELLOW result
  teaching,         // Corner circle - BLUE result
  concerned,        // Corner circle - no sound
  beckoning,        // Corner circle - retry
  withHeadphones,   // Corner circle - Listen Mode fallback
}
```

#### 3.2 Add Microphone Button States
**Create new file:** `lib/features/topic_8_speech_practice/models/mic_state.dart`

```dart
enum MicButtonState {
  ready,            // Gray, pulsing
  pressed,          // Blue, glowing
  recording,        // Blue + sound waves + timer
  processing,       // Spinner
  soundDetected,    // GREEN glow + ripple
  noSound,          // RED pulse
  retry,            // 20% larger, animated pulse
}
```

#### 3.3 Add Progress Display Widget
**Create new file:** `lib/features/topic_8_speech_practice/widgets/progress_dots_widget.dart`

```dart
import 'package:flutter/material.dart';
import '../models/speech_practice_state.dart';

class ProgressDotsWidget extends StatelessWidget {
  final int currentIndex;
  final int totalWords;
  final List<StarType> stars;

  const ProgressDotsWidget({
    super.key,
    required this.currentIndex,
    required this.totalWords,
    required this.stars,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Progress: ${currentIndex + 1} of $totalWords',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF524643),
          ),
        ),
        const SizedBox(width: 12),
        ...List.generate(totalWords, (index) {
          Color dotColor;
          if (index < currentIndex) {
            // Past words - show star color
            switch (stars[index]) {
              case StarType.gold:
                dotColor = const Color(0xFFFFD700);
                break;
              case StarType.yellow:
                dotColor = const Color(0xFFFFC107);
                break;
              case StarType.blue:
                dotColor = const Color(0xFF42A5F5);
                break;
              default:
                dotColor = Colors.grey;
            }
          } else if (index == currentIndex) {
            dotColor = const Color(0xFFFF8A65); // Current word - orange
          } else {
            dotColor = Colors.grey.withOpacity(0.3); // Future words
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 1.5,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
```

#### 3.4 Update Opening Screen Audio References
**File:** `lib/features/topic_8_speech_practice/screens/opening_screen.dart`

```dart
// BEFORE (lines 37-51):
await _audioPlayer.play(AssetSource('sounds/topic_8/intro/opening.mp3'));
_hasPlayedAudio = true;
await Future.delayed(const Duration(milliseconds: 2500));
await Future.delayed(const Duration(milliseconds: 500));
await _audioPlayer.play(
  AssetSource('sounds/topic_8/intro/press_mic.mp3'),
);
await Future.delayed(const Duration(milliseconds: 2000));

// AFTER:
await _audioPlayer.play(AssetSource('sounds/topic_8/opening_1.mp3'));
_hasPlayedAudio = true;
await Future.delayed(const Duration(milliseconds: 1500));
await Future.delayed(const Duration(milliseconds: 500));
await _audioPlayer.play(
  AssetSource('sounds/topic_8/opening_2.mp3'),
);
await Future.delayed(const Duration(milliseconds: 2000));
```

#### 3.5 Update Word Intro Audio References
**File:** `lib/features/topic_8_speech_practice/bloc/speech_practice_bloc.dart`

```dart
// BEFORE (lines 399-406):
Future<void> _onPlayWordIntro(
  PlayWordIntroEvent event,
  Emitter<SpeechPracticeState> emit,
) async {
  // Play word-specific intro audio: "Say [word]!"
  final wordName = state.currentWord.word.toLowerCase();
  await _playAudio('word_intros/say_$wordName.mp3', durationMs: 1500);
}

// AFTER:
Future<void> _onPlayWordIntro(
  PlayWordIntroEvent event,
  Emitter<SpeechPracticeState> emit,
) async {
  // Play word-specific intro audio: "[word]!"
  final wordName = state.currentWord.word.toLowerCase();
  await _playAudio('word_$wordName.mp3', durationMs: 500);
}
```

#### 3.6 Update Stars Display Widget Colors
**File:** `lib/features/topic_8_speech_practice/widgets/stars_display_widget.dart`

Add support for YELLOW and BLUE star colors:

```dart
Color _getStarColor(StarType starType) {
  switch (starType) {
    case StarType.gold:
      return const Color(0xFFFFD700); // Gold
    case StarType.yellow:
      return const Color(0xFFFFC107); // Yellow
    case StarType.blue:
      return const Color(0xFF42A5F5); // Blue
    case StarType.empty:
      return Colors.grey.withOpacity(0.3);
  }
}
```

---

## 📊 IMPACT ASSESSMENT

### Code Files Requiring Changes
1. ✅ `lib/features/topic_8_speech_practice/models/speech_practice_state.dart` - Word list, star enum, initial state
2. ✅ `lib/features/topic_8_speech_practice/models/speech_practice_event.dart` - ProcessSpeechEvent parameters
3. ✅ `lib/features/topic_8_speech_practice/bloc/speech_practice_bloc.dart` - Recognition logic, audio playback, retry logic
4. ✅ `lib/features/topic_8_speech_practice/widgets/stars_display_widget.dart` - Color rendering
5. ✅ `lib/features/topic_8_speech_practice/screens/opening_screen.dart` - Audio references
6. ⚠️ `lib/features/topic_8_speech_practice/screens/summary_screen.dart` - Handle 3 stars, 3 colors
7. ⚠️ `lib/features/topic_8_speech_practice/screens/achievement_screen.dart` - Performance-based messages
8. 🆕 `lib/features/topic_8_speech_practice/widgets/progress_dots_widget.dart` - New widget
9. 🆕 `lib/features/topic_8_speech_practice/models/apty_state.dart` - New model (optional)
10. 🆕 `lib/features/topic_8_speech_practice/models/mic_state.dart` - New model (optional)

### Audio Files Requiring Changes
- **Delete:** 3 word files (Star, Smile, Soup related - 9 files total)
- **Rename/Update:** 10 files
- **Create new:** 5 files (feedback_great, feedback_tried, sfx files)
- **Total audio work:** ~15-20 files

### Testing Required
- [ ] Verify 3-word flow (Sun, Snake, Sand)
- [ ] Test all 3 star types (GOLD, YELLOW, BLUE)
- [ ] Test per-word Listen Mode fallback
- [ ] Verify audio playback timing
- [ ] Test ESL recognition patterns (when implemented)
- [ ] Validate 40-48s total duration
- [ ] Test achievement screen with different star combinations
- [ ] Test summary screen display

---

## 🎯 RECOMMENDATIONS

### Immediate Actions (This Session)
1. ✅ Update word list from 5 to 3 words
2. ✅ Add YELLOW and BLUE star types to enum
3. ✅ Update all star references in codebase
4. ✅ Fix achievement screen for 3 words
5. ✅ Update bloc index checks (4 → 2)

### Short-term Actions (Next Session)
1. ⚠️ Restructure audio files to match script
2. ⚠️ Implement proper ProcessSpeechEvent with 3 qualities
3. ⚠️ Add per-word Listen Mode fallback
4. ⚠️ Update audio playback references

### Long-term Actions (Future Sprint)
1. 🔄 Integrate real speech recognition API (SpeechSuper/Google)
2. 🔄 Implement ESL-optimized phoneme matching
3. 🔄 Add Apty character animation states
4. 🔄 Enhance microphone button visuals
5. 🔄 Add progress dots widget
6. 🔄 Implement parent coaching tips

---

## ✅ CONCLUSION

**Status:** Script V3.0 and current implementation have CRITICAL misalignments

**Priority Changes Required:**
1. **CRITICAL:** Update from 5 to 3 words
2. **CRITICAL:** Implement 3-tier star system (GOLD/YELLOW/BLUE)
3. **CRITICAL:** Replace random recognition with real API integration
4. **HIGH:** Restructure audio files (15 files, optimized durations)
5. **HIGH:** Add per-word Listen Mode fallback
6. **MODERATE:** Enhance visual feedback system

**Estimated Effort:**
- Immediate fixes (word count, star enum): ~2 hours
- Audio file restructuring: ~4-6 hours (recording + integration)
- Speech recognition integration: ~8-12 hours
- Visual enhancements: ~6-8 hours
- **Total:** ~20-28 hours of development work

**Next Steps:**
1. Start with Priority 1 (Critical) changes
2. Test thoroughly with 3 words and 3 star types
3. Plan audio recording session for new/updated files
4. Research and select speech recognition API
5. Implement ESL phoneme matching algorithm

---

**Report Generated:** October 17, 2025  
**Approved By:** [Pending Review]  
**Implementation Status:** NOT STARTED

