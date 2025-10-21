# Project Structure Documentation

## 📁 New Organized Folder Structure

```
lib/
├── main.dart
├── constants/
├── core/
├── extensions/
│
├── features/
│   ├── topic_6_s_detective/          # Topic 6: S Detective Game
│   │   ├── bloc/
│   │   │   ├── s_detective_bloc.dart
│   │   │   ├── s_detective_event.dart
│   │   │   └── s_detective_state.dart
│   │   ├── models/
│   │   │   ├── data.dart
│   │   │   └── letter_item.dart
│   │   ├── screens/
│   │   │   ├── CompletionOutcome.dart
│   │   │   ├── s_detective_screen.dart
│   │   │   └── topic_6.dart
│   │   └── widgets/
│   │       ├── hint_dialog_widget.dart
│   │       ├── letter_grid_widget.dart
│   │       ├── letter_pairs_display_widget.dart
│   │       └── letter_tile_widget.dart
│   │
│   └── topic_8_speech_practice/      # Topic 8: Speech Practice
│       ├── bloc/
│       │   └── speech_practice_bloc.dart
│       ├── models/
│       │   ├── speech_practice_event.dart
│       │   ├── speech_practice_state.dart
│       │   └── word_model.dart
│       ├── screens/
│       │   ├── achievement_screen.dart
│       │   ├── listen_mode_screen.dart
│       │   ├── opening_screen.dart
│       │   ├── parent_tip_screen.dart
│       │   ├── processing_screen.dart
│       │   ├── recording_screen.dart
│       │   ├── result_screen.dart
│       │   ├── speech_practice_screen.dart
│       │   ├── summary_screen.dart
│       │   ├── transition_screen.dart
│       │   └── word_ready_screen.dart
│       ├── services/
│       │   └── silence_gate_v2.dart
│       └── widgets/
│           ├── arrow_animation_widget.dart
│           ├── audio_hint_widget.dart
│           ├── mic_button_widget.dart
│           ├── parent_tip_widget.dart
│           ├── recording_action_button.dart
│           ├── result_screen.dart
│           ├── speech_character_widget.dart
│           ├── stars_display_widget.dart
│           └── word_image_widget.dart
│
└── shared/                           # Shared across topics
    └── widgets/
        ├── celebration_widget.dart
        ├── feedback.dart
        ├── home_screen.dart
        ├── new_app_bar.dart
        ├── opening_screen_widget.dart
        ├── star_display_widget.dart
        ├── star_row.dart
        └── topic_list_screen.dart
```

## 🎯 Organization Principles

### Features Folder
Each topic is self-contained with:
- **bloc/**: State management (BLoC pattern)
- **models/**: Data models and state classes
- **screens/**: Full-screen widgets
- **widgets/**: Reusable UI components specific to the topic
- **services/**: Business logic and utilities (Topic 8 only)

### Shared Folder
Components used across multiple topics:
- **widgets/**: UI components like stars, app bars, celebrations
- Can be imported by any feature

## 📊 File Count Summary

### Topic 6 (S Detective)
- Screens: 3 files
- BLoC: 3 files
- Models: 2 files
- Widgets: 4 files
- **Total: 12 files**

### Topic 8 (Speech Practice)
- Screens: 11 files
- BLoC: 1 file
- Models: 3 files
- Widgets: 10 files
- Services: 1 file
- **Total: 26 files**

### Shared
- Widgets: 8 files
- **Total: 8 files**

### Grand Total: 46 files (organized)

## 🔄 Import Path Examples

### Topic 8 Internal Imports
```dart
// From screen to bloc
import '../bloc/speech_practice_bloc.dart';

// From screen to models
import '../models/speech_practice_state.dart';
import '../models/speech_practice_event.dart';
import '../models/word_model.dart';

// From screen to widgets
import '../widgets/stars_display_widget.dart';
import '../widgets/recording_action_button.dart';

// From screen to services
import '../services/silence_gate_v2.dart';
```

### Topic 6 Internal Imports
```dart
// From screen to bloc
import '../bloc/s_detective_bloc.dart';

// From screen to models
import '../models/data.dart';
import '../models/letter_item.dart';

// From screen to widgets
import '../widgets/letter_grid_widget.dart';
```

### Cross-Topic Imports (Shared)
```dart
// From Topic 6 to shared widgets
import '../../../shared/widgets/star_row.dart';
import '../../../shared/widgets/new_app_bar.dart';
import '../../../shared/widgets/celebration_widget.dart';
import '../../../shared/widgets/opening_screen_widget.dart';
import '../../../shared/widgets/feedback.dart';

// From Topic 8 to shared widgets (if needed)
import '../../../shared/widgets/star_row.dart';
```

### From Main/Shared to Features
```dart
// main.dart
import 'features/topic_8_speech_practice/screens/speech_practice_screen.dart';
import 'shared/widgets/topic_list_screen.dart';

// topic_list_screen.dart (in shared)
import '../../features/topic_6_s_detective/models/data.dart';
import '../../features/topic_6_s_detective/screens/s_detective_screen.dart';
import '../../features/topic_8_speech_practice/screens/speech_practice_screen.dart';
```

## ✅ Benefits of This Structure

### 1. **Clear Separation**
- Each topic is isolated in its own feature folder
- Easy to understand what belongs to what
- Can be developed independently

### 2. **Scalability**
- Easy to add Topic 9, Topic 10, etc.
- Just create new feature folder following the same pattern
- No mixing of concerns

### 3. **Reusability**
- Shared components in one place
- Can be used by any topic
- Single source of truth for common widgets

### 4. **Maintainability**
- Changes to Topic 6 don't affect Topic 8
- Easier to locate files
- Logical organization

### 5. **Team Collaboration**
- Different developers can work on different topics
- Less merge conflicts
- Clear ownership of code

## 🚀 Migration Summary

### Files Moved

**Topic 6 (S Detective):**
- ✅ 3 screens → features/topic_6_s_detective/screens/
- ✅ 3 BLoC files → features/topic_6_s_detective/bloc/
- ✅ 2 models → features/topic_6_s_detective/models/
- ✅ 4 widgets → features/topic_6_s_detective/widgets/

**Topic 8 (Speech Practice):**
- ✅ 11 screens → features/topic_8_speech_practice/screens/
- ✅ 1 BLoC → features/topic_8_speech_practice/bloc/
- ✅ 3 models → features/topic_8_speech_practice/models/
- ✅ 10 widgets → features/topic_8_speech_practice/widgets/
- ✅ 1 service → features/topic_8_speech_practice/services/

**Shared:**
- ✅ 8 widgets → shared/widgets/

### Removed Old Folders
- ❌ lib/bloc/ (deleted)
- ❌ lib/models/ (deleted)
- ❌ lib/screens/ (deleted)
- ❌ lib/widgets/ (deleted)
- ❌ lib/services/ (deleted)

## 📝 Import Update Checklist

✅ main.dart
✅ topic_list_screen.dart
✅ home_screen.dart
✅ s_detective_screen.dart
✅ speech_practice_screen.dart
✅ All Topic 8 screens (11 files)
✅ All Topic 8 widgets (10 files)
✅ speech_practice_bloc.dart
✅ stars_display_widget.dart

## 🎯 Future Topics Template

When adding a new topic (e.g., Topic 9), follow this structure:

```
lib/features/topic_9_[name]/
├── bloc/
│   ├── [name]_bloc.dart
│   ├── [name]_event.dart
│   └── [name]_state.dart
├── models/
│   └── [data_models].dart
├── screens/
│   ├── [name]_screen.dart
│   └── [other_screens].dart
├── services/ (if needed)
│   └── [service_name].dart
└── widgets/
    └── [topic_specific_widgets].dart
```

## 🔧 Common Issues & Solutions

### Issue: Import not found
**Solution**: Check the relative path using `../` correctly

### Issue: Duplicate files
**Solution**: Ensure old folders are deleted after moving

### Issue: Linter showing phantom errors
**Solution**: Run `flutter clean` && `flutter pub get`

### Issue: Widget not found
**Solution**: Check if it's in shared or feature-specific folder

## 📌 Quick Reference

### Finding Files

**Topic 6 Files:**
```
lib/features/topic_6_s_detective/
```

**Topic 8 Files:**
```
lib/features/topic_8_speech_practice/
```

**Shared Files:**
```
lib/shared/widgets/
```

### Import Path Depth

- Within same feature: `../[folder]/file.dart`
- To shared from feature: `../../../shared/widgets/file.dart`
- From shared to feature: `../../features/[topic]/[folder]/file.dart`
- From main to feature: `features/[topic]/[folder]/file.dart`

## ✅ Status

All files successfully organized and all imports updated. No linter errors remaining!


