# Topic 8 - Audio File Mapping

## ✅ Current Audio Structure

```
assets/sounds/topic_8/
├── intro/
│   ├── opening.mp3                    # "Let's practice S words!" (3s)
│   ├── press_mic.mp3                  # "Press the mic and say the word!" (2s)
│   └── listen_mode.mp3                # "That's okay! Let's listen to S words together!" (3s)
│
├── word_intros/
│   ├── say_sun.mp3                    # "Say Sun!" (1.5s)
│   ├── say_snake.mp3                  # "Say Snake!" (1.5s)
│   ├── say_star.mp3                   # "Say Star!" (1.5s)
│   ├── say_smile.mp3                  # "Say Smile!" (1.5s)
│   └── say_soup.mp3                   # "Say Soup!" (1.5s)
│
├── success/
│   ├── sun_good.mp3                   # "Sun! Good!" (1.5s)
│   ├── snake_good.mp3                 # "Snake! Good!" (1.5s)
│   ├── star_good.mp3                  # "Star! Good!" (1.5s)
│   ├── smile_good.mp3                 # "Smile! Good!" (1.5s)
│   └── soup_good.mp3                  # "Soup! Good!" (1.5s)
│
├── fail/
│   └── good_try.mp3                   # "Good try!" (1.0s)
│
└── finish/
    ├── achievement.mp3                # "Wonderful! You practiced S words!" (3s)
    └── transition.mp3                 # "Now let's play a listening game!" (3s)

assets/sounds/
└── oops.wav                           # "Boop" sound for no sound detected (0.5s)
```

## 🎵 Audio Implementation

### Opening Screen
1. **On screen load**: Play `intro/opening.mp3` - "Let's practice S words!" (3s)
2. **After 3s**: Play `intro/press_mic.mp3` - "Press the mic and say the word!" (2s)
3. **User clicks "Start Practice"**: Transition to word practice

### Word Practice (Per Word)
1. **Word Ready**: Play `word_intros/say_[word].mp3` - "Say [Word]!" (1.5s)
2. **User holds mic**: Recording...
3. **Results**:
   - **GOLD Star**: Play `success/[word]_good.mp3` - "[Word]! Good!" (1.5s)
   - **GREEN Star**: Play `fail/good_try.mp3` - "Good try!" (1.0s)
   - **No Sound**: Play `sounds/oops.wav` - "Boop" (0.5s)

### Achievement Screen
1. **On screen load**: Play `finish/achievement.mp3` - "Wonderful! You practiced S words!" (3s)
2. **User clicks "Continue"**: Transition to next topic

### Transition Screen
1. **On screen load**: Play `finish/transition.mp3` - "Now let's play a listening game!" (3s)
2. **Auto-advance**: After audio completes

## 📝 Code Implementation

### Word-Specific Audio Selection
```dart
final wordName = state.currentWord.word.toLowerCase();

// For intro: word_intros/say_${wordName}.mp3
await _playAudio('word_intros/say_$wordName.mp3', durationMs: 1500);

// For success: success/${wordName}_good.mp3
await _playAudio('success/${wordName}_good.mp3', durationMs: 1500);
```

### Audio Methods
- `_playAudio(file, durationMs)` - For topic_8 sounds
- `_playAudioFromRoot(file, durationMs)` - For root sounds folder (oops.wav)

## ⏱️ Timing Flow

| Phase | Audio | Duration | Next Action |
|-------|-------|----------|-------------|
| **Opening** | opening.mp3 | 3s | Play press_mic.mp3 |
| | press_mic.mp3 | 2s | Wait for user |
| **Word Start** | say_[word].mp3 | 1.5s | Show ready state |
| **GOLD Result** | [word]_good.mp3 | 1.5s | Wait 3.5s for animation |
| **GREEN Result** | good_try.mp3 | 1.0s | Wait 1.0s |
| **No Sound** | oops.wav | 0.5s | Allow retry |
| **Achievement** | achievement.mp3 | 3s | Wait for user |
| **Transition** | transition.mp3 | 3s | Auto-advance |

## 🎯 Key Features

✅ All audio waits for completion before proceeding
✅ Word-specific audio for personalized experience
✅ Different timing for GOLD vs GREEN stars
✅ Uses existing oops.wav for no sound feedback
✅ Sequential audio playback in opening screen
✅ Proper cleanup with dispose() methods

## 📂 Asset Registration

Updated `pubspec.yaml`:
```yaml
assets:
  - assets/sounds/topic_8/
  - assets/sounds/topic_8/intro/
  - assets/sounds/topic_8/word_intros/
  - assets/sounds/topic_8/success/
  - assets/sounds/topic_8/fail/
  - assets/sounds/topic_8/finish/
```

