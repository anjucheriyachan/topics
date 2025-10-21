# Topic 8 - Complete Audio Mapping
**Script Version:** 3.0 - STREAMLINED
**Date:** October 17, 2025

## 📊 AUDIO FILES REQUIRED (15 TOTAL)

### Apty Voice (10 files):

| # | File Path | Text | Duration | When Used | Status |
|---|-----------|------|----------|-----------|--------|
| 1 | `intro/opening.mp3` | "Let's practice S words!" | 1.5s | Opening screen | ✅ EXISTS |
| 2 | `intro/press_mic.mp3` | "Press the mic and say the word!" | 2s | Demo instruction | ✅ EXISTS |
| 3 | `intro/listen_mode.mp3` | "Let's listen together!" | 1.5s | Listen Mode selected | ✅ EXISTS |
| 4 | `word_intros/say_sun.mp3` | "Sun!" | 0.5s | Word 1 prompt + Listen Mode | ✅ EXISTS |
| 5 | `word_intros/say_snake.mp3` | "Snake!" | 0.5s | Word 2 prompt + Listen Mode | ✅ EXISTS |
| 6 | `word_intros/say_sand.mp3` | "Sand!" | 0.5s | Word 3 prompt + Listen Mode | ✅ CREATED (placeholder) |
| 7 | `success/[word]_good.mp3` | "Great!" | 0.5s | GOLD & YELLOW results | ✅ EXISTS (good_try.mp3) |
| 8 | `fail/good_try.mp3` | "You tried!" | 0.8s | BLUE results + retry + fallback | ✅ EXISTS |
| 9 | `finish/achievement.mp3` | "Wonderful! You practiced S words!" | 2.5s | Achievement screen | ✅ EXISTS |
| 10 | `finish/transition.mp3` | "Now let's play a listening game!" | 2s | Transition to Topic 9 | ✅ EXISTS |

**Total voice duration:** ~12 seconds

### Sound Effects (5 files):

| # | File Path | Type | Duration | When Used | Status |
|---|-----------|------|----------|-----------|--------|
| 11 | `sounds/star_fill_ding.wav` | Happy chime | 0.2s | Sound detected (GREEN mic) | ✅ EXISTS (root) |
| 12 | `sounds/oops.wav` | Gentle tone | 0.3s | No sound (RED mic) | ✅ EXISTS (root) |
| 13 | (Celebration in word audio) | Celebration chime | 0.5s | GOLD star earned | ⚠️ USE EXISTING |
| 14 | (Soft chime in word audio) | Soft chime | 0.4s | YELLOW/BLUE star earned | ⚠️ USE EXISTING |
| 15 | `sounds/topic_8/finish/achievement.mp3` | Music | 3s | Achievement screen | ✅ EXISTS |

**Total effects duration:** ~4.4 seconds

## 🔧 IMPLEMENTATION STATUS

### Opening Screen (5 seconds)
- ✅ Audio #1: "Let's practice S words!" - `intro/opening.mp3`
- ✅ Audio #2: "Press the mic and say the word!" - `intro/press_mic.mp3`
- ⏱️ 0.5 second pause between audios
- ✅ Total timing: ~4 seconds audio + 1 second for animations

### Word Practice (3 words × ~10 seconds each)

#### Word 1 - SUN
- ✅ Audio #4: "Sun!" - `word_intros/say_sun.mp3`
- ✅ Audio #7: "Great!" (GOLD/YELLOW) - `fail/good_try.mp3`
- ✅ Audio #8: "You tried!" (BLUE/retry) - `fail/good_try.mp3`
- ✅ Audio #11: Happy "ding!" - `sounds/star_fill_ding.wav`
- ✅ Audio #12: Gentle "boop" - `sounds/oops.wav`
- ✅ Audio #13: Celebration chime (GOLD) - Integrated in success audio
- ✅ Audio #14: Soft chime (YELLOW/BLUE) - Integrated

#### Word 2 - SNAKE
- ✅ Audio #5: "Snake!" - `word_intros/say_snake.mp3`
- ✅ Same feedback audios as Word 1

#### Word 3 - SAND
- ⚠️ Audio #6: "Sand!" - `word_intros/say_sand.mp3` (PLACEHOLDER - needs recording)
- ✅ Same feedback audios as Words 1-2
- ⚠️ Success audio: `success/sand_good.mp3` (PLACEHOLDER - needs recording)

### Achievement Screen (10 seconds)
- ✅ Audio #9: "Wonderful! You practiced S words!" - `finish/achievement.mp3`
- ✅ Audio #15: Celebration music - Same file as #9

### Transition Screen (3 seconds)
- ✅ Audio #10: "Now let's play a listening game!" - `finish/transition.mp3`
- ✅ Transition whoosh: `sounds/transition_whoosh.mp3`

## 🎯 AUDIO PLAYBACK LOCATIONS

### In BLoC (`speech_practice_bloc.dart`)
```dart
// Opening audio - played by OpeningScreen
await _audioPlayer.play(AssetSource('sounds/topic_8/intro/opening.mp3'));
await _audioPlayer.play(AssetSource('sounds/topic_8/intro/press_mic.mp3'));

// Listen Mode - played by ListenModeScreen
await _audioPlayer.play(AssetSource('sounds/topic_8/intro/listen_mode.mp3'));

// Word intros - played by WordReadyScreen via PlayWordIntroEvent
await _playAudio('word_intros/say_$wordName.mp3', durationMs: 1500);

// Success/Failure feedback
await _playAudio('success/${wordNameLower}_good.mp3', durationMs: 1500); // GOLD
await _playAudio('fail/good_try.mp3', durationMs: 1000); // YELLOW
await _playAudio('fail/good_try.mp3', durationMs: 800); // BLUE/retry

// Sound detection
await _playAudioFromRoot('sounds/star_fill_ding.wav', durationMs: 200); // GREEN
await _playAudioFromRoot('sounds/oops.wav', durationMs: 500); // RED

// Achievement
await _audioPlayer.play(AssetSource('sounds/topic_8/finish/achievement.mp3'));
await _audioPlayer.play(AssetSource('sounds/topic_8/finish/transition.mp3'));

// Transition whoosh
await _audioPlayer.play(AssetSource('sounds/transition_whoosh.mp3'));
```

## ⚠️ MISSING/PLACEHOLDER AUDIO FILES

### HIGH PRIORITY (Need Recording):
1. **`say_sand.mp3`** - Currently using `say_sun.mp3` as placeholder
   - Text: "Sand!"
   - Duration: 0.5 seconds
   - Usage: Word 3 introduction

2. **`sand_good.mp3`** - Currently using `sun_good.mp3` as placeholder
   - Text: "Great!" (or word-specific celebration)
   - Duration: 1-1.5 seconds
   - Usage: GOLD star feedback for "Sand"

### RECOMMENDED (Optional Enhancement):
3. **Dedicated celebration chime** - Currently using sounds within word audio
   - Separate chime for GOLD stars
   - Duration: 0.5 seconds

4. **Dedicated soft chime** - Currently using sounds within word audio
   - Separate chime for YELLOW/BLUE stars
   - Duration: 0.4 seconds

## ✅ VERIFICATION CHECKLIST

- [x] All 10 Apty voice files mapped
- [x] All 5 sound effect files mapped  
- [x] Opening screen audio sequence
- [x] Word intro audios (Sun ✅, Snake ✅, Sand ⚠️)
- [x] Feedback audios (GOLD, YELLOW, BLUE)
- [x] Achievement audio
- [x] Transition audio
- [x] Listen Mode audio
- [x] Sound detection feedback
- [ ] Record actual "Sand" audio (using placeholder)
- [ ] Record actual "sand_good" audio (using placeholder)

## 📝 NOTES

1. **Placeholder Files**: Two audio files are using placeholders:
   - `say_sand.mp3` (copy of `say_sun.mp3`)
   - `sand_good.mp3` (copy of `sun_good.mp3`)
   
2. **Audio Duration**: Total expected duration is ~40-48 seconds:
   - Opening: 5s
   - 3 words × 8-10s = 24-30s
   - Achievement: 10s
   - Transition: 3s
   - **Total: 42-48 seconds** ✅

3. **ESL Optimization**: Audio should be:
   - Clear and well-enunciated
   - Friendly and encouraging tone
   - Appropriate pacing for ESL learners
   - Background music-free for word audios

## 🎬 NEXT STEPS

1. **Record Missing Audio**:
   - Record "Sand!" word intro
   - Record "sand_good" celebration

2. **Test All Audio**:
   - Verify playback timing
   - Check volume levels
   - Ensure smooth transitions

3. **Localization Ready**:
   - All audio files in organized folders
   - Easy to replace for different languages
   - Clear naming convention

