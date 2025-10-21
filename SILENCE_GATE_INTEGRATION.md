# SilenceGateV2 Integration for Real Speech Detection

## Overview
Integrated `SilenceGateV2` for robust, real-time speech detection using actual audio amplitude monitoring instead of simulated detection. The system now uses a sophisticated noise gate with calibration and hysteresis for accurate sound detection.

## Key Changes

### 1. New Service: SilenceGateV2
Created `lib/services/silence_gate_v2.dart` with advanced audio detection:

**Features:**
- **Noise Calibration**: Measures room noise for 350ms before detection
- **Adaptive Threshold**: Sets gate dynamically based on ambient noise
- **Hysteresis Band**: Prevents flickering between sound/silence states
- **Absolute Floor Check**: Filters out A/C hum and electrical noise
- **Continuous Speech Detection**: Requires 220ms of continuous speech

**Parameters:**
```dart
SilenceGateV2(
  recorder,
  timeoutMs: 1400,      // Max wait time for speech
  calibrateMs: 350,     // Calibration duration
  minSpeechMs: 220,     // Min continuous speech time
  deltaDb: 10,          // Rise above noise floor (dB)
  absFloorDb: -45,      // Absolute minimum level
  hysteresisDb: 3,      // Smoothing band (dB)
)
```

### 2. Real Audio Recording
The BLoC now uses actual `AudioRecorder`:

```dart
class SpeechPracticeBloc {
  final AudioRecorder _recorder = AudioRecorder();
  
  @override
  Future<void> close() {
    _recorder.dispose();
    return super.close();
  }
}
```

### 3. Recording Flow with Real Detection

**StartRecordingEvent:**
```dart
Future<void> _onStartRecording(...) async {
  // Start recording
  emit(state.copyWith(
    phase: GamePhase.recording,
    isRecording: true,
    isSoundDetectedWhileRecording: false,
  ));

  // Start actual audio recording
  if (await _recorder.hasPermission()) {
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: '/path/to/recording.m4a',
    );

    // Use SilenceGateV2 for real-time speech detection
    final silenceGate = SilenceGateV2(_recorder);
    final speechDetected = await silenceGate.waitForSpeech();

    if (state.isRecording && speechDetected) {
      // Turn microphone and waves GREEN
      emit(state.copyWith(isSoundDetectedWhileRecording: true));
    }
  }
}
```

**StopRecordingEvent:**
```dart
Future<void> _onStopRecording(...) async {
  // Stop actual recording
  await _recorder.stop();
  
  // Check if sound was detected
  final soundDetected = state.isSoundDetectedWhileRecording;
  
  if (soundDetected) {
    // Go straight to processing (5 sec delay)
    emit(state.copyWith(phase: GamePhase.processing));
    await Future.delayed(const Duration(seconds: 5));
    // Show result...
  } else {
    // Show "Try again!" (no delay)
    emit(state.copyWith(phase: GamePhase.noSound));
  }
}
```

### 4. Delay Optimization

**Removed Delays (Instant):**
- ❌ Listening phase - No delay
- ❌ Sound detection - No delay (real-time)
- ❌ Sound detected feedback - No delay
- ❌ Transition phase - 300ms only

**Kept Delays (5 seconds):**
- ✅ Processing phase - 5 seconds
- ✅ Result display - 5 seconds

### 5. New Flow Timing

```
Press and Hold
    ↓ (instant)
Recording Phase
🔵 Blue mic + Blue waves
"Listening... (Hold to continue)"
    ↓ (350ms calibration + real-time detection)
Speech Detected by SilenceGateV2
🟢 Green mic + Green waves
"Listening... (Hold to continue)"
    ↓ (user releases)
Processing Phase
🟠 Orange mic + Spinner
"Checking..."
    ↓ (5 seconds)
Result Phase
⭐ Star animation
"✨ Sun! ✨"
    ↓ (5 seconds)
Next Word
```

## Technical Implementation

### Noise Gate Algorithm

1. **Calibration (350ms):**
   ```dart
   // Collect baseline noise samples
   baseline.add(db);
   // Calculate 60th percentile noise floor
   final noiseFloor = _percentile(baseline, 0.60);
   ```

2. **Gate Calculation:**
   ```dart
   final riseGate = (noiseFloor + 10dB).clamp(-80, -5);
   final fallGate = (riseGate - 3dB).clamp(-90, -8);
   ```

3. **Detection Loop:**
   ```dart
   if (db >= riseGate) {
     aboveMs += 20;  // Accumulate time above gate
   } else if (db <= fallGate) {
     aboveMs = 0;    // Reset if below hysteresis
   }
   
   if (aboveMs >= 220ms) {
     spoken = true;  // Speech detected!
   }
   ```

4. **Sanity Check:**
   ```dart
   // At least one frame must reach -45dB
   if (!hitAbsFloor) return false;
   ```

### Benefits of SilenceGateV2

✅ **Real Audio Detection**: Uses actual microphone input
✅ **Noise Adaptive**: Adjusts to ambient room noise
✅ **Filters False Positives**: Ignores A/C hum, electrical noise
✅ **Smooth Detection**: Hysteresis prevents flicker
✅ **Robust**: Requires continuous speech, not just spikes
✅ **Fast Response**: Detects speech within ~220ms
✅ **Configurable**: All thresholds can be tuned

### Comparison: Old vs New

| Feature | Old (Simulated) | New (SilenceGateV2) |
|---------|----------------|---------------------|
| Detection | Random 80% | Real audio amplitude |
| Timing | Fixed 800ms | Adaptive (~350-1400ms) |
| Noise Handling | None | Calibrated noise floor |
| Accuracy | Random | High (actual speech) |
| False Positives | N/A | Filtered (abs floor) |
| Delays | 30 seconds | 5 seconds (processing only) |

## User Experience

### Recording Flow

1. **Press and Hold**
   - Instant blue microphone
   - Calibration happens in background (350ms)
   - User doesn't notice calibration

2. **Start Speaking**
   - SilenceGateV2 monitors amplitude
   - When speech detected (220ms continuous):
     - Mic turns GREEN
     - Waves turn GREEN
   - User gets instant visual confirmation

3. **Release Button**
   - Recording stops
   - If green was shown → Processing (5 sec)
   - If stayed blue → "Try again!" (instant)

4. **Result**
   - Star animation (5 sec)
   - Auto-advance to next word

### Total Time per Word

**With Speech Detected:**
```
Recording: Variable (user holds)
Processing: 5 seconds
Result: 5 seconds
Total after release: ~10 seconds
```

**Without Speech (Retry):**
```
Recording: Variable
"Try again!": 1 second
Retry: Instant
```

## Configuration Tuning

If speech detection needs adjustment:

```dart
// In StartRecordingEvent handler
final silenceGate = SilenceGateV2(
  _recorder,
  timeoutMs: 2000,      // ↑ More time to speak
  calibrateMs: 500,     // ↑ Longer calibration
  minSpeechMs: 300,     // ↑ Require longer speech
  deltaDb: 8,           // ↓ More sensitive
  absFloorDb: -50,      // ↓ Lower minimum level
  hysteresisDb: 4,      // ↑ More stability
);
```

### Tuning Guidelines

- **Too many false negatives**: Decrease `deltaDb` or `absFloorDb`
- **Too many false positives**: Increase `deltaDb` or `absFloorDb`
- **Flickering green/blue**: Increase `hysteresisDb`
- **Detection too slow**: Decrease `minSpeechMs`
- **Detection too fast**: Increase `minSpeechMs`

## Files Modified

1. ✅ `lib/services/silence_gate_v2.dart` (NEW)
2. ✅ `lib/bloc/speech_practice/speech_practice_bloc.dart`
   - Added `AudioRecorder` instance
   - Integrated `SilenceGateV2`
   - Removed simulation logic
   - Removed unnecessary delays
   - Added actual recording start/stop

## Permissions Required

Ensure microphone permissions are set in:

**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>NSMicrophoneUsageDescription</key>
<string>We need access to your microphone for speech practice.</string>
```

## Testing Checklist

- [ ] Press and hold - blue microphone shows
- [ ] Speak - microphone turns green
- [ ] Release - processing starts (5 sec)
- [ ] Result shows (5 sec)
- [ ] Silent recording - "Try again!" shows
- [ ] Retry works after no sound
- [ ] Works in quiet environment
- [ ] Works in noisy environment
- [ ] Filters out background hum
- [ ] Detects all 5 words correctly

## Troubleshooting

**Microphone never turns green:**
- Check microphone permissions
- Lower `deltaDb` threshold
- Lower `absFloorDb` threshold
- Increase `timeoutMs`

**Too sensitive (green on silence):**
- Increase `deltaDb`
- Increase `minSpeechMs`
- Check for A/C hum in recording

**Flickers between blue/green:**
- Increase `hysteresisDb`
- Increase `calibrateMs`


