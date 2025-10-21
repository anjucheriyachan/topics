# Speech Practice Glitch Fixes

## Issues Fixed

### 1. UI Glitches Between Words
**Problem**: Previous word's UI was briefly visible when transitioning to the next word, causing flickering and confusion.

**Solution**:
- Added a **transition phase** between words with a 300ms delay
- Implemented `AnimatedSwitcher` with fade animation for smooth screen transitions
- Added unique keys to each screen state to force proper rebuilds
- Clear all feedback and recognition quality before moving to next word

### 2. Insufficient Result Display Time
**Problem**: Star result was only shown for 1 second, not giving enough time for celebration.

**Solution**:
- **Increased result display time from 1 second to 5 seconds**
- This allows children to:
  - See the star animation
  - Read the feedback message
  - Celebrate their achievement
  - Feel accomplished before moving on

### 3. Rapid Word Transitions on Max Attempts
**Problem**: When max attempts (2) was reached, the screen immediately jumped to the next word without proper feedback.

**Solution**:
- Show encouraging message: "Let's try the next word!" for 2 seconds
- Add transition phase with 300ms delay
- Clear all state before advancing
- Total wait time: **3+ seconds** before next word appears

### 4. Animation State Persistence
**Problem**: Animations from previous words continued into the next word (pulse, glow, waves).

**Solution**:
- Added `didUpdateWidget` lifecycle method to detect word changes
- Reset all animation controllers when word index changes
- Ensures clean slate for each new word

### 5. Layout Jumps During Recording
**Problem**: Screen "shook" when sound waves appeared/disappeared during recording.

**Solution**:
- Fixed height container (80px) for status area
- Prevents layout shifts when content changes
- Used `mainAxisSize: MainAxisSize.min` for columns

## Implementation Details

### BLoC Changes

#### Result Phase Timing
```dart
// OLD:
await Future.delayed(const Duration(seconds: 1));

// NEW:
await Future.delayed(const Duration(seconds: 5));
```

#### Transition Phase Added
```dart
// Before moving to next word:
emit(state.copyWith(
  phase: GamePhase.transition,
  feedbackText: null,
  recognitionQuality: RecognitionQuality.none,
));

await Future.delayed(const Duration(milliseconds: 300));
add(NextWordEvent());
```

#### Max Attempts Handling
```dart
// Show encouraging message
emit(state.copyWith(
  feedbackText: "Let's try the next word!",
));

await Future.delayed(const Duration(seconds: 2));

// Transition
emit(state.copyWith(
  phase: GamePhase.transition,
  feedbackText: null,
));

await Future.delayed(const Duration(milliseconds: 300));
add(NextWordEvent());
```

### UI Changes

#### Screen Transitions
```dart
// Added AnimatedSwitcher for smooth fades
AnimatedSwitcher(
  duration: const Duration(milliseconds: 300),
  child: _buildScreen(state),
)
```

#### Unique Keys for Each Screen
```dart
// Forces rebuild when changing between screens
WordReadyScreen(
  key: ValueKey('word-ready'),
);

TransitionScreen(
  key: ValueKey('transition'),
);
```

#### Animation Reset Logic
```dart
@override
void didUpdateWidget(WordReadyScreen oldWidget) {
  super.didUpdateWidget(oldWidget);
  final bloc = context.read<SpeechPracticeBloc>();
  if (_lastWordIndex != bloc.state.currentWordIndex) {
    _lastWordIndex = bloc.state.currentWordIndex;
    _resetAnimations();
  }
}

void _resetAnimations() {
  _pulseController.reset();
  _pulseController.repeat(reverse: true);
  _glowController.reset();
  _waveController.reset();
  _waveController.repeat();
}
```

## Timing Summary

### Per Word Flow (Sound Detected)
| Phase | Duration | Description |
|-------|----------|-------------|
| Recording | 2.0 sec | Capture audio with blue mic |
| Sound Detected | 0.5 sec | Green check feedback |
| Processing | 0.5 sec | Orange spinner |
| **Result Display** | **5.0 sec** | **Star animation + celebration** |
| Transition | 0.3 sec | Fade out/in |
| **Total** | **8.3 sec** | **Complete cycle** |

### Per Word Flow (No Sound)
| Phase | Duration | Description |
|-------|----------|-------------|
| Recording | 2.0 sec | Capture audio |
| No Sound Feedback | 1.0 sec | Red mic + "Try again!" |
| Retry Prompt | - | Return to ready state |
| **After 2nd Attempt** | **+3.0 sec** | **Encouraging message + transition** |

### Benefits of Changes

✅ **No More Glitches**: Clean transitions between words
✅ **Proper Celebration Time**: 5 seconds to enjoy success
✅ **Smooth Animations**: No carryover from previous words
✅ **Better Feedback**: Clear messaging at max attempts
✅ **No Layout Jumps**: Fixed height containers prevent shaking
✅ **Professional Feel**: Fade transitions feel polished

## Files Modified

1. `lib/bloc/speech_practice/speech_practice_bloc.dart`
   - Increased result display time to 5 seconds
   - Added transition phase logic
   - Improved max attempts handling

2. `lib/widgets/speech_practice/screens/word_ready_screen.dart`
   - Added animation reset logic
   - Track word index changes
   - Fixed height status container

3. `lib/screens/speech_practice_screen.dart`
   - Added AnimatedSwitcher for transitions
   - Added unique keys to screens
   - Moved screen building to separate method

4. `lib/widgets/speech_practice/screens/transition_screen.dart`
   - Created blank transition screen
   - Shows during word changes

## Testing Recommendations

1. **Test Full Flow**: Complete all 5 words and verify no glitches
2. **Test Max Attempts**: Let 2 attempts fail, verify smooth transition
3. **Test Quick Success**: Get GOLD immediately, verify 5-second display
4. **Test Mixed Results**: Get some GOLD, some GREEN, verify star colors
5. **Test Animations**: Verify each word starts with fresh animations

