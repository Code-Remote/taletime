# TaleTime UI/UX Flow Specification

## User Journey Overview

```mermaid
graph LR
    A[App Launch] --> B{First Time?}
    B -->|Yes| C[Select Age Screen]
    B -->|No| D[Main Menu]
    C --> D
    D --> E[Create Story]
    D --> F[Saved Stories]
    D --> G[Settings]
    E --> H[Character Setup]
    H --> I[Character Select]
    I --> J[Story Setting]
    J --> K[Story Line Setup]
    K --> L[Story Tale]
    L --> M{Event?}
    M -->|Yes| N[Story Event]
    M -->|No| O{Last Page?}
    N --> L
    O -->|No| L
    O -->|Yes| P[Story End/Share]
    P --> D
```

## Screen Specifications

### 1. Select Age Screen
**Route**: `/age-select`
**First Display**: Only on first app launch

#### Layout
```
┌─────────────────────────┐
│      TaleTime           │
│                         │
│   How old are you?      │
│                         │
│   ┌─────────────┐       │
│   │   3-5       │       │
│   │   years     │       │
│   └─────────────┘       │
│                         │
│   ┌─────────────┐       │
│   │   6-8       │       │
│   │   years     │       │
│   └─────────────┘       │
│                         │
│   ┌─────────────┐       │
│   │   9-12      │       │
│   │   years     │       │
│   └─────────────┘       │
│                         │
└─────────────────────────┘
```

#### Components
- Large, colorful age range buttons
- Fun animations on hover/tap
- Child-friendly illustrations for each age group
- No back button (mandatory selection)

#### Interactions
- Tap age range → Save to SharedPreferences → Navigate to Main Menu

---

### 2. Main Menu Screen
**Route**: `/main-menu`

#### Layout
```
┌─────────────────────────┐
│      TaleTime           │
│                         │
│   ┌─────────────┐       │
│   │  📖         │       │
│   │ Create New  │       │
│   │   Story     │       │
│   └─────────────┘       │
│                         │
│   ┌─────────────┐       │
│   │  📚         │       │
│   │   Saved     │       │
│   │  Stories    │       │
│   └─────────────┘       │
│                         │
│   ┌─────────────┐       │
│   │  ⚙️         │       │
│   │  Settings   │       │
│   └─────────────┘       │
│                         │
└─────────────────────────┘
```

#### Components
- Large, touch-friendly buttons
- Animated icons
- Background matching age group theme
- Optional: Character mascot

#### Interactions
- Create New Story → Navigate to Character Setup
- Saved Stories → Navigate to Story Library
- Settings → Navigate to Settings

---

### 3. Setup Character Screen
**Route**: `/character/setup`

#### Layout
```
┌─────────────────────────┐
│  ← Create Your Hero     │
├─────────────────────────┤
│                         │
│  Hero Name:             │
│  ┌──────────────────┐   │
│  │ [Generated name] │   │
│  └──────────────────┘   │
│                         │
│  What kind of hero?     │
│  [Animal] [Mythical]    │
│  [Person] [Robot]       │
│                         │
│  Hero Traits:           │
│  [Brave] [Friendly]     │
│  [Smart] [Funny]        │
│  [Strong] [Kind]        │
│                         │
│  Colors:                │
│  [Red] [Blue] [Green]   │
│  [Yellow] [Purple]      │
│                         │
│     [Generate Hero →]   │
│                         │
└─────────────────────────┘
```

#### Components
- Text field with generated name placeholder
- Filter chips for hero type selection
- Trait selection chips (max 3)
- Color preference chips
- Generate button

#### Interactions
- Type selection → Update available traits
- Trait selection → Visual feedback (max 3)
- Generate Hero → Show loading → Navigate to Select Character

---

### 4. Select Character Screen
**Route**: `/character/select`

#### Layout
```
┌─────────────────────────┐
│  ← Choose Your Hero     │
├─────────────────────────┤
│                         │
│  Generating heroes...   │
│                         │
│  ┌────────┬────────┐    │
│  │        │        │    │
│  │ Hero 1 │ Hero 2 │    │
│  │        │        │    │
│  └────────┴────────┘    │
│                         │
│  ┌────────┬────────┐    │
│  │        │        │    │
│  │ Hero 3 │ Hero 4 │    │
│  │        │        │    │
│  └────────┴────────┘    │
│                         │
│     [Regenerate]        │
│                         │
└─────────────────────────┘
```

#### Components
- Loading animation during generation
- Grid of 4 generated character images
- Selection border on tap
- Regenerate button
- Auto-proceed when character selected

#### Interactions
- Tap character → Highlight selection → Navigate to Story Setting
- Regenerate → Generate new batch of characters

---

### 5. Setup Story Setting Screen
**Route**: `/story/setting`

#### Layout
```
┌─────────────────────────┐
│  ← Choose Your World    │
├─────────────────────────┤
│                         │
│  Where will your        │
│  adventure happen?      │
│                         │
│  ┌─────────────────┐    │
│  │ 🏰 Castle      │    │
│  └─────────────────┘    │
│                         │
│  ┌─────────────────┐    │
│  │ 🌳 Forest      │    │
│  └─────────────────┘    │
│                         │
│  ┌─────────────────┐    │
│  │ 🚀 Space       │    │
│  └─────────────────┘    │
│                         │
│  ┌─────────────────┐    │
│  │ 🏙️ City        │    │
│  └─────────────────┘    │
│                         │
└─────────────────────────┘
```

#### Components
- Visual setting cards with illustrations
- Age-appropriate options only
- Animated selection feedback

#### Interactions
- Tap setting → Save selection → Navigate to Story Line Setup

---

### 6. Setup Story Line Screen
**Route**: `/story/setup`

#### Layout
```
┌─────────────────────────┐
│  ← Create Your Story    │
├─────────────────────────┤
│                         │
│  Tap the colored words  │
│  to change them!        │
│                         │
│  A [young wizard]       │
│  who discovers a        │
│  [magic amulet]         │
│  that gives them        │
│  the power to           │
│  [control time]         │
│                         │
│                         │
│    [Start Adventure →]  │
│                         │
└─────────────────────────┘
```

#### Components
- Story template with highlighted keywords
- Bottom sheet selector for keyword options
- Visual preview of changes

#### Keyword Selection Bottom Sheet
```
┌─────────────────────────┐
│  Choose one:            │
│                         │
│  • magic amulet         │
│  • ancient sword        │
│  • golden compass       │
│  • crystal ball         │
│  • enchanted book       │
│                         │
└─────────────────────────┘
```

#### Interactions
- Tap keyword → Show bottom sheet with options
- Select option → Update template → Close sheet
- Start Adventure → Navigate to Story Tale

---

### 7. Story Tale Screen
**Route**: `/story/tale`

#### Layout
```
┌─────────────────────────┐
│  Page 1 of 8            │
├─────────────────────────┤
│                         │
│  ┌─────────────────┐    │
│  │                 │    │
│  │  Story Image    │    │
│  │                 │    │
│  └─────────────────┘    │
│                         │
│  Once upon a time,      │
│  [Hero Name] found      │
│  a magic amulet in      │
│  the enchanted forest.  │
│  It glowed with a       │
│  mysterious light...    │
│                         │
│        [Next →]         │
│                         │
└─────────────────────────┘
```

#### Components
- Story image (AI-generated)
- Story text (3-5 sentences)
- Page indicator
- Next button
- Page flip animation

#### Interactions
- Next → Page flip animation → Load next page or event

---

### 8. Story Tale Event Screen
**Route**: `/story/event`

#### Layout
```
┌─────────────────────────┐
│  What should [Hero]     │
│  do next?               │
├─────────────────────────┤
│                         │
│  ┌─────────────────┐    │
│  │                 │    │
│  │  Event Image    │    │
│  │                 │    │
│  └─────────────────┘    │
│                         │
│  ┌─────────────────┐    │
│  │   Follow the    │    │
│  │   glowing path  │    │
│  │       🌟        │    │
│  └─────────────────┘    │
│                         │
│  ┌─────────────────┐    │
│  │  Investigate    │    │
│  │   the sounds    │    │
│  │       🔍        │    │
│  └─────────────────┘    │
│                         │
└─────────────────────────┘
```

#### Components
- Event description
- Two choice cards with icons
- Visual feedback on selection

#### Interactions
- Tap choice → Animate selection → Generate story branch → Navigate to Story Tale

---

### 9. Story End Share Screen
**Route**: `/story/end`

#### Layout
```
┌─────────────────────────┐
│    The End! 🎉          │
├─────────────────────────┤
│                         │
│  Great job, [Hero]!     │
│                         │
│  ┌─────────────────┐    │
│  │                 │    │
│  │  Final Image    │    │
│  │                 │    │
│  └─────────────────┘    │
│                         │
│  Your story has been    │
│  saved!                 │
│                         │
│  ┌──────────────────┐   │
│  │   Share Story    │   │
│  │       📤         │   │
│  └──────────────────┘   │
│                         │
│  ┌──────────────────┐   │
│  │   New Story      │   │
│  │       ✨         │   │
│  └──────────────────┘   │
│                         │
│  ┌──────────────────┐   │
│  │   Main Menu      │   │
│  │       🏠         │   │
│  └──────────────────┘   │
│                         │
└─────────────────────────┘
```

#### Components
- Celebration animation
- Final story image
- Share button
- Navigation options

#### Interactions
- Share → Open system share sheet
- New Story → Navigate to Character Setup
- Main Menu → Navigate to Main Menu

---

### 10. Saved Stories Screen
**Route**: `/stories`

#### Layout
```
┌─────────────────────────┐
│  ← My Stories           │
├─────────────────────────┤
│                         │
│  ┌────────┬────────┐    │
│  │ Story 1│ Story 2│    │
│  │        │        │    │
│  │ [Date] │ [Date] │    │
│  └────────┴────────┘    │
│                         │
│  ┌────────┬────────┐    │
│  │ Story 3│ Story 4│    │
│  │        │        │    │
│  │ [Date] │ [Date] │    │
│  └────────┴────────┘    │
│                         │
│  [Delete Mode]          │
│                         │
└─────────────────────────┘
```

#### Components
- Grid view of story covers
- Story title and date
- Delete mode toggle
- Long press for options

#### Interactions
- Tap story → Open story viewer
- Long press → Show options (Share, Delete)
- Delete mode → Select multiple → Confirm delete

---

### 11. Settings Screen
**Route**: `/settings`

#### Layout
```
┌─────────────────────────┐
│  ← Settings             │
├─────────────────────────┤
│                         │
│  Age Group              │
│  [6-8 years]    [🔒]    │
│                         │
│  ─────────────────      │
│                         │
│  Sound Effects          │
│  [ON] ○───────          │
│                         │
│  ─────────────────      │
│                         │
│  Text Size              │
│  A [━━━━●━━━] A         │
│                         │
│  ─────────────────      │
│                         │
│  Clear All Stories      │
│  [Delete All]           │
│                         │
│  ─────────────────      │
│                         │
│  About TaleTime         │
│  Version 1.0.0          │
│                         │
└─────────────────────────┘
```

#### Components
- Age change with lock icon (requires verification)
- Toggle switches
- Sliders for adjustments
- Destructive action confirmation

#### Adult Verification Dialog
```
┌─────────────────────────┐
│  Parent Verification    │
│                         │
│  What is 7 + 8?         │
│                         │
│  ┌──────────────────┐   │
│  │                  │   │
│  └──────────────────┘   │
│                         │
│  [Cancel]  [Confirm]    │
└─────────────────────────┘
```

---

## Design System

### Typography by Age Group

#### Ages 3-5
- Headers: 24-28pt, Bold, Sans-serif
- Body: 18-20pt, Regular
- Buttons: 20pt, Bold
- Minimal text, icon-heavy

#### Ages 6-8
- Headers: 22-24pt, Bold
- Body: 16-18pt, Regular
- Buttons: 18pt, Semi-bold
- Balanced text and visuals

#### Ages 9-12
- Headers: 20-22pt, Semi-bold
- Body: 14-16pt, Regular
- Buttons: 16pt, Medium
- More text-based interface

### Color Schemes

#### Ages 3-5
- Primary: Bright, saturated colors
- Background: Light pastels
- Accents: Rainbow palette
- High contrast for readability

#### Ages 6-8
- Primary: Vibrant but balanced
- Background: Soft gradients
- Accents: Complementary colors
- Playful but not overwhelming

#### Ages 9-12
- Primary: Sophisticated colors
- Background: Subtle patterns
- Accents: Muted tones
- More mature aesthetic

### Component Specifications

#### Buttons
- Minimum touch target: 48x48dp
- Border radius: 12-16dp (younger), 8-12dp (older)
- Shadow/elevation for depth
- Pressed state animation

#### Cards
- Corner radius: 16dp
- Elevation: 4-8dp
- Padding: 16dp minimum
- Touch feedback ripple

#### Loading States
- Animated character mascot
- Progress indicators with text
- Fun facts or tips while waiting
- Estimated time remaining

#### Animations
- Page transitions: 300ms
- Button feedback: 150ms
- Page flip: 500ms
- Loading spinner: continuous

### Accessibility

#### Visual
- WCAG AA contrast ratios
- Colorblind-safe palettes
- Clear visual hierarchy
- Focus indicators

#### Interaction
- Large touch targets
- Clear navigation paths
- Consistent gestures
- Undo capabilities

#### Content
- Age-appropriate language
- Visual instructions
- Audio feedback (optional)
- Help tooltips

## Error States

### Network Error
```
┌─────────────────────────┐
│                         │
│        😔              │
│                         │
│  Oops! No internet      │
│                         │
│  Check your connection  │
│  and try again          │
│                         │
│     [Try Again]         │
│                         │
└─────────────────────────┘
```

### Generation Error
```
┌─────────────────────────┐
│                         │
│        🎨              │
│                         │
│  Creating magic...      │
│  taking extra time      │
│                         │
│  [Spinner animation]    │
│                         │
│     [Keep Waiting]      │
│     [Try Different]     │
│                         │
└─────────────────────────┘
```

## Navigation Patterns

### Back Navigation
- Always available except on Age Selection
- Consistent placement (top-left)
- Clear icon (← or back arrow)
- Confirmation on data loss

### Forward Progress
- Clear next/continue buttons
- Progress indicators where applicable
- Auto-advance where appropriate
- Skip options for experienced users

### Bottom Navigation
- Not used in MVP (simple linear flow)
- Future: Quick access to library/settings