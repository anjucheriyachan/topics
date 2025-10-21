# Educational Activity App - UI Design Documentation

## Overview
This document provides UI specifications for educational activity applications, including fonts, sizes, colors, and styling features for all screens and components.

## Color Palette
- **Primary Orange**: `#FF8A65`
- **Dark Red**: `#B93A14`
- **Dark Brown**: `#524643`
- **Golden Yellow**: `#FFD700`
- **Success Green**: `#4CAF50`
- **Error Red**: `#FF5722`
- **Blue**: `#2196F3`

## Screen Specifications

### 1. Main Activity Screen

#### Header Section
- **Back Button**:
  - Icon: `Icons.arrow_back_ios`
  - Size: `20px`
  - Color: `#524643`

- **Character Container**:
  - Size: `50x50px`
  - Background: `White`
  - Shape: `Circle`
  - Shadow: `Light shadow with 8px blur`

- **Title Text**:
  - Font Size: `26px`
  - Font Weight: `Bold`
  - Color: `#B93A14`
  - Letter Spacing: `0.5`

#### Progress Display
- **Size**: `30px`
- **Spacing**: `2px`
- **Count**: 6 items

#### Activity Container
- **Padding**: `12px vertical, 12px horizontal`
- **Background**: `White`
- **Border Radius**: `25px`
- **Layout**: 4 rows × 3 columns

#### Instruction Text
- **Font Size**: `16px`
- **Font Style**: `Italic`
- **Font Weight**: `Semi-Bold`
- **Color**: `#524643`
- **Padding**: `20px horizontal, 20px vertical`

### 2. Welcome Screen

#### Title Section
- **Icon**: `Icons.search`
- **Icon Size**: `28px`
- **Icon Color**: `#B93A14`
- **Title Font Size**: `28px`
- **Title Font Weight**: `Bold`
- **Title Color**: `#B93A14`

#### Character Container
- **Size**: `220x220px`
- **Background**: `White with 95% opacity`
- **Shape**: `Circle`
- **Shadow**: `Medium shadow with 25px blur`
- **Padding**: `10px all sides`

#### Instruction Text
- **Font Size**: `18px`
- **Font Style**: `Italic`
- **Color**: `#524643`
- **Font Weight**: `Medium`

#### Progress Preview
- **Count**: 6 items
- **Icon**: `Icons.star_border`
- **Color**: `#FF8A65`
- **Size**: `28px`
- **Padding**: `4px horizontal`

#### Start Button
- **Icon**: `Icons.search`
- **Icon Size**: `26px`
- **Label**: "Start Activity"
- **Label Font Size**: `20px`
- **Label Font Weight**: `Bold`
- **Background Color**: `#FF8A65`
- **Foreground Color**: `White`
- **Minimum Size**: `240x56px`
- **Border Radius**: `28px`
- **Elevation**: `0`

### 3. Interactive Grid

#### Grid Layout
- **Rows**: 4
- **Columns**: 3
- **Total Items**: 12
- **Row Padding**: `12px vertical`
- **Column Padding**: `8px horizontal`

#### Interactive Tiles
- **Size**: `85x85px`
- **Font Family**: `Arial`
- **Font Size**: `58px`
- **Font Weight**: `Bold`
- **Color**: `White`

#### States
- **Normal**: Colored text
- **Correct Tap**: Golden circle with sparkles
- **Wrong Tap**: Grey circle with shake
- **Hint**: Golden pulsing circle
- **Completed**: Greyed out with 20% opacity

### 4. Completion Screen

#### Character Container
- **Size**: `100x100px`
- **Background**: `White with 95% opacity`
- **Shape**: `Circle`
- **Shadow**: `Medium shadow with 25px blur`
- **Padding**: `10px all sides`

#### Title
- **Text**: "Great Job!"
- **Font Size**: `32px`
- **Font Weight**: `Bold`
- **Color**: `#B93A14`

#### Progress Display
- **Count**: 6 items
- **Size**: `30x30px`

#### Achievement Pairs
- **Count**: 3 pairs
- **Uppercase Letter**:
  - Size: `55x55px`
  - Font Size: `32px`
  - Color: `#FFD700`
- **Lowercase Letter**:
  - Size: `42x42px`
  - Font Size: `24px`
  - Color: `#FFD700`

#### Character Image
- **Height**: `150px`

#### Success Message
- **Text**: "You completed it!"
- **Font Size**: `24px`
- **Font Weight**: `Bold`
- **Color**: `#B93A14`

#### Continue Button
- **Background Color**: `#FF8A65`
- **Border Radius**: `30px`
- **Padding**: `30px horizontal, 15px vertical`
- **Shadow**: `Medium shadow with 10px blur`
- **Text Font Size**: `20px`
- **Text Font Weight**: `Bold`
- **Text Color**: `White`
- **Arrow Icon**: `Icons.arrow_forward_ios_outlined`
- **Arrow Size**: `28px`

### 5. Feedback Overlay

#### Container
- **Padding**: `32px horizontal, 24px vertical`
- **Margin**: `40px horizontal`
- **Background**: `White`
- **Border Radius**: `20px`
- **Shadow**: `Medium shadow with 20px blur`

#### Text
- **Font Size**: `32px`
- **Font Weight**: `Bold`
- **Letter Spacing**: `0.5`
- **Color**: Dynamic based on message type
  - Success: `#4CAF50` (Green)
  - Error: `#FF5722` (Red/Orange)
  - Default: `#2196F3` (Blue)

### 6. Help Dialog

#### Container
- **Background**: `White`
- **Border Radius**: `20px`
- **Shadow**: `Medium shadow with 10px blur`
- **Padding**: `30px all sides`

#### Title
- **Text**: "Need help?"
- **Font Size**: `24px`
- **Font Weight**: `Bold`
- **Color**: `#B93A14`

#### Buttons
- **Show Hint Button**:
  - Background: `#FF8A65`
  - Foreground: `White`
  - Size: `200x50px`
  - Border Radius: `25px`
  - Icon: `Icons.lightbulb` (size: 22px)
  - Text: "Show Hint" (size: 18px)

- **Keep Trying Button**:
  - Foreground: `#FF8A65`
  - Border: `1px solid #FF8A65`
  - Size: `200x50px`
  - Border Radius: `25px`
  - Icon: `Icons.check` (size: 24px)
  - Text: "Keep Trying" (size: 14px)

## Typography

### Font Families
- **Primary**: System default
- **Letter Tiles**: Arial

### Font Sizes
- **Large Titles**: 32px (celebration), 28px (opening)
- **Medium Titles**: 26px (game), 24px (hint dialog)
- **Body Text**: 18px (opening), 16px (instructions)
- **Small Text**: 14px (button labels)
- **Letter Tiles**: 58px
- **Feedback**: 32px

### Font Weights
- **Bold**: Titles, buttons
- **Semi-Bold**: Instructions, app bar
- **Medium**: Opening text
- **Normal**: Body text

## Spacing & Layout

### Padding Standards
- **Small**: 8px
- **Medium**: 12px, 16px, 20px
- **Large**: 24px, 30px, 32px
- **Extra Large**: 40px, 50px

### Border Radius
- **Small**: 15px (activity cards)
- **Medium**: 20px (dialogs, feedback)
- **Large**: 25px (buttons, grid container)
- **Extra Large**: 28px (main buttons), 30px (continue button)

### Shadows
- **Light**: 8px to 25px blur
- **Medium**: 10px to 20px blur
- **Heavy**: 25px blur
- **Opacity**: 10% to 20%
