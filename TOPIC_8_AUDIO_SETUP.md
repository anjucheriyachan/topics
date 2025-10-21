# Topic 8 - Speech Practice Audio Setup

## Audio Folder Structure

All audio files for Topic 8 should be placed in: `assets/sounds/topic_8/`

### Required Folders and Audio Files

```
assets/sounds/topic_8/
├── intro/
│   └── say_word.mp3              # "Say [word]!" (1.5s)
│
├── success/
│   └── word_good.mp3              # "[Word]! Good!" (1.5s)
│
├── feedback/
│   ├── good_try.mp3               # "Good try!" (1.0s)
│   ├── try_again.mp3              # "Try again!" (0.8s)
│   └── lets_try_next.mp3          # "Let's try the next word!" (1.5s)
│
└── celebration/
    └── (optional celebration sounds)
```

## Audio Implementation Details

### 1. **Intro Audio** (1.5s)
- **When**: Beginning of each word
- **File**: `intro/say_word.mp3`
- **Content**: "Say Sun!" / "Say Snake!" / "Say Star!" etc.
- **Duration**: 1500ms

### 2. **Success Audio** (1.5s) - GOLD Star
- **When**: Word recognized perfectly
- **File**: `success/word_good.mp3`
- **Content**: "Sun! Good!" / "Snake! Good!" etc.
- **Duration**: 1500ms

### 3. **Feedback Audio** - GREEN Star
- **When**: Sound detected but not perfect
- **File**: `feedback/good_try.mp3`
- **Content**: "Good try!"
- **Duration**: 1000ms

### 4. **Try Again Audio**
- **When**: No sound detected
- **File**: `feedback/try_again.mp3`
- **Content**: "Try again!"
- **Duration**: 800ms

### 5. **Next Word Audio**
- **When**: Max attempts reached
- **File**: `feedback/lets_try_next.mp3`
- **Content**: "Let's try the next word!"
- **Duration**: 1500ms

## Audio Flow Examples

### GOLD Star (Perfect Recognition)
1. User speaks → Processing (1s)
2. Play success audio: "Sun! Good!" (1.5s)
3. Wait 2s → Star animation starts
4. Star animation plays (1.5s)
5. Celebration animation overlays
6. Move to next word

### GREEN Star (Sound Detected)
1. User speaks → Processing (1s)
2. Play feedback audio: "Good try!" (1.0s)
3. Wait 1s
4. Move to next word (no star animation)

### No Sound Detected
1. User holds mic but no sound
2. Play feedback: "Try again!" (0.8s)
3. Return to ready state
4. After 2 attempts: "Let's try the next word!" (1.5s) → next word

## Implementation Notes

- All audio waits for completion before proceeding
- Audio files are played using `AudioPlayer` from `audioplayers` package
- Path format: `AssetSource('sounds/topic_8/[folder]/[file].mp3')`
- Timing is managed with `Future.delayed()` based on audio duration

## Creating Audio Files

### Recommended Settings:
- **Format**: MP3
- **Sample Rate**: 44.1 kHz
- **Bit Rate**: 128 kbps
- **Channels**: Stereo or Mono
- **Quality**: Clear, child-friendly voice
- **Background**: Minimal or no background noise

### Voice Guidelines:
- Enthusiastic and encouraging tone
- Clear pronunciation
- Appropriate pace for children
- Consistent volume across all files

