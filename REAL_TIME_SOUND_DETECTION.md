# Real-Time Sound Detection During Recording

## Overview
Implemented real-time visual feedback when sound is detected during recording. The microphone and sound waves change from blue to green when sound is detected, while the user is still holding the button.

## Key Changes

### 1. New State Property
Added `isSoundDetectedWhileRecording` to track sound detection during recording:

```dart
class SpeechPracticeState {
  // ... existing properties
  final bool isSoundDetectedWhileRecording;
}
```

### 2. Real-Time Sound Detection Logic

**StartRecordingEvent Handler:**
```dart
Future<void> _onStartRecording(...) async {
  // Start recording
  emit(state.copyWith(
    phase: GamePhase.recording,
    isRecording: true,
    isSoundDetectedWhileRecording: false,
  ));

  // Wait 800ms then check for sound
  await Future.delayed(const Duration(milliseconds: 800));
  
  if (state.isRecording) {
    // Simulate sound detection (80% chance)
    final soundDetected = DateTime.now().millisecond % 10 < 8;
    if (soundDetected) {
      emit(state.copyWith(
        isSoundDetectedWhileRecording: true, // Turn green!
      ));
    }
  }
}
```

### 3. Visual Feedback Changes

**Microphone Color:**
```dart
case GamePhase.recording:
  // Blue initially, green when sound detected
  micColor = state.isSoundDetectedWhileRecording 
      ? Colors.green 
      : Colors.blue;
  break;
```

**Sound Waves Color:**
```dart
Widget _buildSoundWaves() {
  final waveColor = state.isSoundDetectedWhileRecording 
      ? Colors.green 
      : Colors.blue;
  
  // Use waveColor for all wave bars
}
```

### 4. Removed 30-Second Debug Delay
Removed the debug delay after recording stops for normal operation:

```dart
Future<void> _onStopRecording(...) async {
  // Stop recording
  emit(state.copyWith(isRecording: false));
  
  // Immediately proceed to sound detection feedback
  // (No more 30-second wait)
}
```

## User Experience Flow

### Recording with Sound Detection

```
1. User Presses and Holds
   ┌─────────────────────────────────────┐
   │      [🌞 SUN]                      │
   │      Sun                            │
   │      Say "Sun"!                     │
   │                                     │
   │   [🎤 BLUE + Blue Waves]           │
   │   "Listening... (Hold to continue)" │
   └─────────────────────────────────────┘

2. After 800ms - Sound Detected (Still Holding)
   ┌─────────────────────────────────────┐
   │      [🌞 SUN]                      │
   │      Sun                            │
   │      Say "Sun"!                     │
   │                                     │
   │   [🎤 GREEN + Green Waves]         │
   │   "Listening... (Hold to continue)" │
   └─────────────────────────────────────┘

3. User Releases
   → Proceeds to processing phase
```

### Recording without Sound Detection

```
1. User Holds
   [🎤 BLUE + Blue Waves]
   "Listening... (Hold to continue)"

2. 800ms passes - No Sound
   [🎤 BLUE + Blue Waves]  ← Stays blue
   "Listening... (Hold to continue)"

3. User Releases
   → Shows "Try again!" feedback
```

## Benefits

✅ **Real-Time Feedback**: User knows immediately when sound is detected
✅ **Confidence Boost**: Green color confirms the app is hearing them
✅ **Better UX**: Visual confirmation during recording
✅ **Natural Flow**: Press → Blue → Green (if sound) → Release
✅ **No Delays**: Removed 30-second debug delays for normal operation

## Technical Details

### Timing
- Recording starts immediately on press
- Sound detection check happens after **800ms**
- If sound detected, UI changes to green
- User can continue holding as long as needed
- On release, processing begins

### State Management
```
Press Down
    ↓
isRecording: true
isSoundDetectedWhileRecording: false
Colors: Blue
    ↓ (800ms)
Sound Check
    ↓ (if detected)
isSoundDetectedWhileRecording: true
Colors: Green (mic + waves)
    ↓
User still holding...
    ↓
Release
    ↓
isRecording: false
Process audio
```

### Color Transitions
| Phase | Microphone | Waves | Text |
|-------|-----------|-------|------|
| Ready | Gray | N/A | "Press and hold to speak" |
| Recording (no sound) | Blue | Blue | "Listening..." |
| Recording (sound detected) | Green | Green | "Listening..." |
| Processing | Orange | N/A | "Checking..." |
| Result | N/A | N/A | "✨ Sun! ✨" |

## Implementation Notes

### Why 800ms?
- Gives user time to start speaking
- Long enough to detect actual speech
- Short enough for responsive feedback
- Can be adjusted based on testing

### Simulation Logic
```dart
// 80% chance of detecting sound
final soundDetected = DateTime.now().millisecond % 10 < 8;
```

In production, this would be replaced with actual audio amplitude detection from the microphone.

### State Reset
The `isSoundDetectedWhileRecording` flag is reset:
- When starting a new recording
- When moving to the next word
- When starting word practice

## Future Enhancements

- [ ] Real audio amplitude detection (replace simulation)
- [ ] Continuous sound level monitoring (not just once at 800ms)
- [ ] Visual amplitude bars that scale with volume
- [ ] Different colors for different volume levels
- [ ] Haptic feedback when sound is detected
- [ ] Show decibel level indicator
- [ ] Record and display waveform visualization

