# Topic 8: Required Audio Files

Based on Script VERSION 3.0

## Directory Structure

```
assets/sounds/topic_8/
├── intro/
│   ├── opening.mp3          # Audio #1: "Let's practice S words!" (1.5s)
│   ├── press_mic.mp3        # Audio #2: "Press the mic and say the word!" (2s)
│   └── listen_mode.mp3      # Audio #3: "Let's listen together!" (1.5s)
├── word_intros/
│   ├── Sun.mp3              # Audio #4: "Sun!" (0.5s)
│   ├── Snake.mp3            # Audio #5: "Snake!" (0.5s)
│   └── Sand.mp3             # Audio #6: "Sand!" (0.5s)
├── success/
│   └── great.mp3            # Audio #7: "Great!" (0.5s)
├── fail/
│   └── you_tried.mp3        # Audio #8: "You tried!" (0.8s)
└── finish/
    ├── achievement.mp3      # Audio #9: "Wonderful! You practiced S words!" (2.5s)
    └── transition.mp3       # Audio #10: "Now let's play a listening game!" (2s)

assets/sounds/ (root)
├── oops.wav                 # Audio #12: Gentle "boop" for no sound (0.3s)
└── star_fill_ding.wav       # Audio #13: Celebration chime for GOLD star (0.5s)
                             # Audio #14: Soft chime for YELLOW/BLUE (0.4s) - can use same file
```

## Audio Files Summary (15 Total)

### Apty Voice (10 files)
1. **opening.mp3** - "Let's practice S words!"
2. **press_mic.mp3** - "Press the mic and say the word!"
3. **listen_mode.mp3** - "Let's listen together!"
4. **Sun.mp3** - "Sun!"
5. **Snake.mp3** - "Snake!"
6. **Sand.mp3** - "Sand!"
7. **great.mp3** - "Great!" (used for GOLD & YELLOW)
8. **you_tried.mp3** - "You tried!" (used for BLUE & retry)
9. **achievement.mp3** - "Wonderful! You practiced S words!"
10. **transition.mp3** - "Now let's play a listening game!"

### Sound Effects (5 files)
11. *(Not used - sound detection handled by mic visual)*
12. **oops.wav** - Gentle "boop" for no sound
13. **star_fill_ding.wav** - Celebration chime for GOLD star
14. **star_fill_ding.wav** - Same file used for YELLOW/BLUE (softer in code)
15. *(Not implemented yet - celebration music)*

## Files to Remove/Not Use

### Removed from Old Implementation
- ❌ `say_sun.mp3` - replaced by `Sun.mp3`
- ❌ `say_snake.mp3` - replaced by `Snake.mp3`
- ❌ `say_sand.mp3` - replaced by `Sand.mp3`
- ❌ `sun_good.mp3` - removed (word-specific success)
- ❌ `snake_good.mp3` - removed (word-specific success)
- ❌ `sand_good.mp3` - removed (word-specific success)
- ❌ `good_try.mp3` - replaced by `you_tried.mp3`

## Current Implementation Status

### ✅ Implemented
- Word intro files: Sun.mp3, Snake.mp3, Sand.mp3
- Success audio: great.mp3
- Fail audio: you_tried.mp3
- No sound: oops.wav
- Star ding: star_fill_ding.wav

### ⚠️ Need to Create
- `sounds/topic_8/intro/opening.mp3`
- `sounds/topic_8/intro/press_mic.mp3`
- `sounds/topic_8/intro/listen_mode.mp3`
- `sounds/topic_8/success/great.mp3`
- `sounds/topic_8/fail/you_tried.mp3`
- `sounds/topic_8/finish/achievement.mp3`
- `sounds/topic_8/finish/transition.mp3`

### 📝 Notes
- All word files use first-letter capitalization (Sun.mp3, Snake.mp3, Sand.mp3)
- Total audio duration: ~12 seconds (voice) + ~4.4 seconds (effects)
- Keep files small and compressed for mobile
- Preload all audio on activity start

