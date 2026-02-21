# IronForge UI Map & Navigation Flow

**App Name:** IronForge
**Theme:** Dark theme with orange/amber accent (#FF6B35) and secondary teal (#2EC4B6)
**Platform:** iOS

---

## Navigation Structure

### Tab Bar (4 tabs)

The app uses a bottom tab bar with 4 primary sections:

1. **Workout** — Main tab for workout generation and execution
2. **Body** — Recovery heatmap and Results/Strength scores
3. **Targets** — Weekly set targets and progress tracking
4. **Log** — History, streaks, milestones, and past workouts

---

## Screen Inventory

### Onboarding Flow (Modal, shown once)

**Purpose:** Collect user preferences and configure initial training plan.

1. **Welcome Screen**
   - App introduction and value proposition
   - Hero imagery/animation
   - "Get Started" CTA button
   - Skip to defaults option

2. **Experience Level**
   - Three-option selector: Beginner / Intermediate / Advanced
   - Description for each level
   - Navigation: Back, Next

3. **Training Goal**
   - Four-option selector: Strength / Hypertrophy / Endurance / General Fitness
   - Brief description of each goal
   - Navigation: Back, Next

4. **Equipment Setup**
   - Gym type selector (Home / Commercial Gym / Garage Gym / Hotel Gym)
   - Available equipment checklist:
     - Barbell
     - Dumbbells
     - Kettlebells
     - Resistance Bands
     - Pull-up Bar
     - Bench (Flat/Incline/Adjustable)
     - Squat Rack/Power Rack
     - Cable Machine
     - Leg Press
     - Other machines (expandable list)
   - Navigation: Back, Next

5. **Training Schedule**
   - Days per week selector (2-7 days)
   - Preferred training days (weekday selector grid)
   - "Flexible schedule" toggle for adaptive planning
   - Navigation: Back, Next

6. **Duration Preference**
   - Default workout duration slider (15-90 minutes)
   - Visual time indicator with increments (15, 30, 45, 60, 75, 90 min)
   - "Can adjust per workout" helper text
   - Navigation: Back, Next

7. **Body Weight (Optional)**
   - Weight input with unit selector (kg/lbs)
   - "Why we ask" expandable explanation
   - Skip option
   - Navigation: Back, Next

8. **Ready Screen**
   - Summary of selections:
     - Experience level
     - Training goal
     - Days per week
     - Duration preference
     - Equipment available
   - "Start Training" CTA button (primary action)
   - "Edit" links for each section

---

### Workout Tab Screens

#### 1. Workout Home

**Primary screen for workout generation and management.**

**Layout:**
- **Header:** Date, greeting, streak badge
- **Today's Suggested Workout Card:**
  - Workout name (e.g., "Upper Push Power")
  - Exercise count (e.g., "6 exercises")
  - Target muscles strip with percentage indicators:
    - Horizontal bar showing muscle group distribution
    - Color-coded segments (Chest 35%, Shoulders 30%, Triceps 20%, Core 15%)
  - Metadata chips:
    - Duration (e.g., "45-60 min")
    - Equipment (e.g., "Barbell, Dumbbells")
    - Goal (e.g., "Strength")
    - Level (e.g., "Intermediate")
  - **Primary CTA:** "Start Workout" button (prominent, orange accent)
  - **Secondary Actions:**
    - "Swap" button (generates alternative workout)
    - Overflow menu (•••): Share, Save as Template, View Details

**Additional Elements:**
- Quick access to saved templates (horizontal scrollable list)
- "No workout today" rest day indicator (when applicable)
- Settings gear icon (top-right)

**Navigation:**
- Tap "Start Workout" → Active Session
- Tap "Swap" → Swap/Mods Panel
- Tap card → Workout Detail
- Tap overflow → context menu
- Tap saved template → Workout Detail

---

#### 2. Swap/Mods Panel (Bottom Sheet)

**Purpose:** Modify or swap the suggested workout.

**Options:**
1. **Duration Override**
   - Slider (15-90 min) to adjust workout length
   - Shows estimated exercise count change

2. **Swap Muscle Focus**
   - Grid of muscle group options:
     - Upper Push
     - Upper Pull
     - Lower Body
     - Full Body
     - Core
     - Custom selection
   - Generates new workout based on selection

3. **Pick from Saved Templates**
   - List of user's saved workout templates
   - Preview cards with exercise count and target muscles

4. **Create from Scratch**
   - Opens workout builder interface
   - Navigation: → Create from Scratch Builder

5. **On-Demand Library**
   - Browse pre-built workouts by category:
     - By muscle group
     - By goal (strength/hypertrophy/endurance)
     - By duration
     - By equipment

**Actions:**
- "Generate" button (applies changes)
- "Cancel" button (dismisses sheet)

---

#### 3. Workout Detail

**Purpose:** Preview full exercise list before starting workout.

**Layout:**
- **Header:**
  - Workout name
  - Target muscles visualization
  - Duration estimate
  - Equipment tags
  - Share button
  - Save as template button

- **Exercise List:**
  - Numbered exercise cards (reorderable via drag handle)
  - Each card shows:
    - Exercise name
    - Muscle group thumbnail/icon
    - Sets × reps format (e.g., "3 × 8-10")
    - Weight suggestion (if applicable)
    - Rest time between sets
  - Tap exercise → Exercise Detail sheet

- **Action Buttons:**
  - "Start Workout" (primary, bottom)
  - "Edit Workout" (secondary)

**Navigation:**
- Tap "Start Workout" → Active Session
- Tap exercise → Exercise Detail
- Drag handle → reorder exercises
- Back button → Workout Home

---

#### 4. Exercise Detail (Sheet)

**Purpose:** Detailed information about a specific exercise.

**Layout:**
- **Header:**
  - Exercise name
  - Muscle group tags (primary/secondary)
  - Equipment required

- **Content Sections:**
  1. **Instructions/Form Cues**
     - Step-by-step execution guide
     - Video thumbnail (if available)

  2. **Muscle Diagram**
     - Anatomical illustration showing primary and secondary muscles
     - Color-coded highlights

  3. **Plate Calculator** (for barbell exercises)
     - Target weight input
     - Bar weight selector (45 lb / 35 lb / 20 lb / custom)
     - Available plates checklist (from equipment settings)
     - Visual representation: `[Bar] [45][45] | [45][45] [Bar]`
     - Total plates per side displayed

  4. **History Chart**
     - Line graph showing weight progression over time
     - Date range selector (1M / 3M / 6M / 1Y / All)
     - Data points: weight × reps for each session

  5. **Personal Notes**
     - Free-text input for exercise-specific notes
     - Previous notes displayed with timestamps

**Actions:**
- "Done" button (dismisses sheet)
- "Add to Workout" (if accessed from library)
- "Swap Exercise" (if accessed during workout planning)

---

#### 5. Active Session

**Purpose:** Real-time workout tracking and set logging.

**Layout:**
- **Top Bar:**
  - Elapsed time
  - Progress bar (exercises completed / total)
  - Pause button
  - End workout button (×)

- **Current Exercise Card (Central Focus):**
  - Exercise name (large, prominent)
  - Muscle group tags
  - Form cue reminder (collapsible)
  - Video thumbnail (tap to expand)

- **Set Logging Interface:**
  - Set grid/list:
    - Set number
    - Target reps (e.g., "8-10")
    - Weight input (number pad access)
    - Reps completed input
    - Previous workout reference (ghosted text: "Last: 135 lb × 8")
    - Checkmark/complete state
  - Quick weight adjustment buttons (+5, +10, -5, -10)
  - "Add Set" button (to exceed planned sets)

- **Rest Timer (Circular Countdown):**
  - Appears after completing a set
  - Displays countdown (e.g., "1:30")
  - Circular progress ring (orange accent)
  - "Skip Rest" button
  - Sound/haptic feedback at completion
  - Adjustable (tap to modify duration)

- **RiR Prompt (After Last Set):**
  - "Reps in Reserve?" prompt
  - Buttons: 0, 1, 2, 3, 4, 5+ RiR
  - Optional skip

- **Navigation Controls:**
  - "Previous Exercise" button (bottom-left)
  - "Next Exercise" button (bottom-right, prominent)
  - Swipe gestures for navigation

- **Additional Actions:**
  - Exercise notes button (add workout-specific comments)
  - Swap exercise button (replace with alternative)
  - Exercise detail button (view instructions/form)

**States:**
- Active set logging
- Rest timer countdown
- RiR input
- Transitioning between exercises

**Navigation:**
- Tap "Next Exercise" → next exercise in sequence
- Complete all exercises → Workout Summary
- Tap "End Workout" → confirmation dialog → Workout Summary (partial)
- Tap "Pause" → pause state with resume/end options

---

#### 6. Workout Summary

**Purpose:** Review completed workout and save results.

**Layout:**
- **Header:**
  - "Workout Complete!" or "Workout Paused" message
  - Celebration animation (for complete workouts)

- **Stats Overview:**
  - Total duration (HH:MM:SS)
  - Total volume (weight × reps × sets, in lbs or kg)
  - Estimated calories burned
  - Average rest time
  - Completion rate (if paused early)

- **Muscle Groups Hit:**
  - Visual breakdown similar to workout card
  - Percentage distribution across muscle groups
  - Color-coded bar chart

- **PRs Achieved:**
  - List of personal records broken:
    - Exercise name
    - New record (weight × reps)
    - Previous record comparison
    - Badge/trophy icon
  - "No PRs this session" message if none

- **Exercise Breakdown:**
  - Expandable list of completed exercises
  - Each shows: sets completed, reps, weights used, RiR

- **Notes Section:**
  - Free-text input for overall workout notes
  - Voice-to-text option

- **Actions:**
  - "Save as Template" button (optional)
    - Prompts for template name
    - Saves exercise structure with set/rep schemes
  - "Done" button (primary, saves to log and returns to Workout Home)
  - "Share" button (export summary as image/text)

**Navigation:**
- Tap "Done" → Workout Home (Log Tab updated)
- Tap "Save as Template" → template name input → saved templates library
- Automatic save to workout log

---

### Body Tab Screens

#### 1. Body Home

**Purpose:** Central hub for recovery tracking and strength results.

**Layout:**
- **Segmented Control (Top):**
  - Recovery (default)
  - Results

**Tab Content:**
- Recovery View (when Recovery selected)
- Results View (when Results selected)

**Navigation:**
- Tap segment → switch between Recovery/Results views

---

#### 2. Recovery View

**Purpose:** Visual representation of muscle group freshness and recovery status.

**Layout:**
- **Anatomical Body Avatar (Central):**
  - Front view (default)
  - Back view (accessible via rotation button/gesture)
  - Color-coded muscle groups:
    - **Green:** Fresh (ready to train, 3+ days rest)
    - **Yellow:** Moderate (2 days rest, trainable)
    - **Red:** Fatigued (0-1 days rest, needs recovery)
  - Tap muscle group → detail popup with:
    - Muscle group name
    - Days since last trained
    - Last workout that targeted this muscle
    - Volume from last session
    - Suggested rest time remaining

- **Rotation Controls:**
  - Front/Back toggle button (or swipe gesture)
  - Smooth 180° rotation animation

- **Summary Stats (Top):**
  - "X days since last workout" (if no recent sessions)
  - "X fresh muscle groups" (count of green muscles)
  - "Next suggested muscle group: [name]"

- **Recovery Insights (Bottom Section):**
  - "Ready to Train" list (muscle groups fully recovered)
  - "Still Recovering" list (muscle groups in yellow/red)
  - Recommendation: "Great day for [muscle group] workout"

**Interaction:**
- Tap muscle → detailed recovery info popup
- Swipe left/right → rotate body view
- Pull to refresh → update recovery calculations

---

#### 3. Results View

**Purpose:** Track strength progression and benchmark performance.

**Layout:**

1. **Overall Strength Score (Top Section):**
   - Large numerical score (e.g., "742")
   - Subtitle: "mSTRENGTH Score"
   - Trend indicator: ↑ +12 from last month
   - Sparkline/bar chart showing score history (last 6 months)
   - Info button → explanation of scoring methodology

2. **Category Breakdown (Middle Section):**
   - Three category cards:

     **Push mSTRENGTH:**
     - Score (e.g., "245")
     - Trend arrow (↑ ↓ →)
     - Change value (e.g., "+5")
     - Mini progress bar

     **Pull mSTRENGTH:**
     - Score (e.g., "238")
     - Trend arrow
     - Change value
     - Mini progress bar

     **Leg mSTRENGTH:**
     - Score (e.g., "259")
     - Trend arrow
     - Change value
     - Mini progress bar

   - Tap card → detailed breakdown for that category

3. **Benchmark Lifts Section (Bottom):**
   - List of key compound exercises with current maxes:
     - **Bench Press:** 225 lb (1RM estimated)
     - **Squat:** 315 lb
     - **Deadlift:** 405 lb
     - **Overhead Press:** 135 lb
     - **Pull-ups:** Bodyweight + 45 lb
   - Each shows:
     - Exercise name
     - Current max (1RM or rep max)
     - Date of last PR
     - Trend indicator
     - Tap → historical chart and progression

**Data Visualization:**
- Line charts for trends (selectable time ranges)
- Color-coding: green for improvements, amber for plateaus, red for regressions

**Navigation:**
- Tap category card → detailed category analysis screen
- Tap benchmark lift → exercise progression detail screen

---

### Targets Tab Screens

#### 1. Targets Home

**Purpose:** Track weekly set volume targets and progress.

**Layout:**

1. **Overall Progress (Top Section):**
   - **Hexagon Progress Chart:**
     - Central hexagon filled to percentage completion (e.g., 65%)
     - Large percentage number in center
     - Color gradient: red (low) → amber → green (complete)
     - Subtitle: "of weekly target completed"
   - Weekly target summary:
     - "X / Y sets completed this week"
     - Days remaining in week
     - "On track" / "Behind pace" / "Ahead of schedule" status

2. **Category Cards (Middle Section):**
   - Three cards for Push / Pull / Leg categories:

     **Push:**
     - Sets completed: 18 / 30
     - Progress bar (60% filled)
     - Color: orange/amber for in-progress
     - Muscle groups included: Chest, Shoulders, Triceps

     **Pull:**
     - Sets completed: 22 / 30
     - Progress bar (73% filled)
     - Muscle groups included: Back, Biceps, Rear Delts

     **Legs:**
     - Sets completed: 12 / 25
     - Progress bar (48% filled)
     - Muscle groups included: Quads, Hamstrings, Glutes, Calves

   - Tap card → detailed muscle group breakdown

3. **Weekly Timeline (Bottom Section):**
   - 7-day horizontal timeline
   - Each day shows:
     - Day of week
     - Sets completed that day
     - Muscle groups trained (icons)
     - Future days show planned/suggested workouts

**Detailed Muscle Group Breakdown (Drill-down):**
- When tapping a category card:
  - Shows per-muscle-group targets
  - Example for Push:
    - Chest: 12 / 18 sets
    - Shoulders: 10 / 18 sets
    - Triceps: 8 / 12 sets
  - Visual progress bars for each
  - "Add Workout" CTA to increase volume

**Target Adjustment:**
- Settings button → adjust weekly volume targets
- Auto-adjusts based on training frequency and experience level

**Navigation:**
- Tap hexagon → weekly summary details
- Tap category card → muscle group breakdown
- Tap day in timeline → that day's workout details (if logged)

---

### Log Tab Screens

#### 1. Log Home

**Purpose:** Personal profile, workout history, and progress tracking.

**Layout:**

1. **Profile Header (Top Section):**
   - User name (editable, tap to change)
   - Avatar/profile picture (optional)
   - Key stats:
     - Total workouts completed (e.g., "127 workouts")
     - Member since date
     - Current experience level badge
   - Milestone badges (horizontal scrollable strip):
     - Icons for earned achievements
     - Locked/grayed badges for unearned
     - Tap badge strip → Milestones screen
   - Weekly goal progress:
     - "X / Y days this week"
     - Circular or bar progress indicator
   - Current streak:
     - Flame icon + number (e.g., "7 day streak")
     - Color: orange accent

2. **Weekly Workout Report Banner (Dismissable):**
   - "Your Week in Review" header
   - Summary stats:
     - Workouts completed
     - Total volume
     - Most trained muscle group
   - "View Full Report" CTA
   - Dismiss (×) button
   - Appears on Mondays, dismissable for the week

3. **Calendar Section:**
   - **Weekly View (Default):**
     - 7-day horizontal calendar
     - Current week highlighted
     - Each day shows:
       - Date
       - Workout indicator (dot or bar)
       - Duration (if workout completed)
       - Tap day → day detail or "No workout" state
   - **Month View (Optional Toggle):**
     - Full month calendar
     - Days with workouts highlighted
     - Heat map style (darker = more volume)
   - Navigation arrows: previous/next week or month

4. **Past Workouts List (Bottom Section, Scrollable):**
   - Chronological list of completed workouts (most recent first)
   - Each workout card shows:
     - Date and day of week
     - Workout name (e.g., "Upper Push Power")
     - Duration (HH:MM)
     - Muscle groups trained (icon strip with percentages)
     - Volume stat (total weight moved)
     - PR badge (if any PRs achieved)
     - Tap card → Workout History Detail
   - Infinite scroll / pagination for older workouts
   - Search/filter options:
     - By date range
     - By muscle group
     - By workout type

**Actions:**
- Tap profile header → edit profile screen
- Tap milestone badges → Milestones screen
- Tap weekly report banner → Weekly Report screen
- Tap calendar day → day detail (if workout exists) or Workout Home (if empty)
- Tap past workout card → Workout History Detail
- Pull to refresh → update data

**Navigation:**
- Settings gear icon (top-right) → Settings Home

---

#### 2. Workout History Detail

**Purpose:** Review a specific past workout session.

**Layout:**
- **Header:**
  - Date and time of workout
  - Duration
  - Workout name
  - Share button

- **Summary Stats:**
  - Total volume
  - Sets completed
  - Reps completed
  - Average rest time
  - Calories burned (estimate)
  - Muscle groups breakdown (percentage chart)

- **Exercise Breakdown:**
  - List of exercises performed (in order)
  - Each exercise shows:
    - Exercise name
    - Sets × reps × weight for each set
    - Example: "Set 1: 135 lb × 10, Set 2: 155 lb × 8"
    - RiR values (if logged)
    - Notes (if any)

- **PRs Achieved:**
  - List of personal records from this session
  - Badge indicators

- **Workout Notes:**
  - User's notes from the session
  - Timestamp

**Actions:**
- "Repeat Workout" button → loads workout as template into Workout Detail
- "Share" button → export summary
- "Delete Workout" (destructive action, confirmation required)

**Navigation:**
- Back button → Log Home
- Tap "Repeat Workout" → Workout Detail screen with pre-filled exercises

---

#### 3. Milestones

**Purpose:** Achievement tracking and gamification.

**Layout:**
- **Header:**
  - "Milestones" title
  - Progress: "X of Y unlocked"

- **Badge Gallery:**
  - Grid layout of achievement badges
  - Each badge shows:
    - Icon/illustration
    - Achievement name (e.g., "First Workout", "10 Day Streak", "1000 lb Squat")
    - Description
    - State: Earned (full color) or Locked (grayscale)
    - Earned date (for unlocked badges)

- **Categories:**
  - Workout Count (e.g., 1, 10, 50, 100, 250, 500)
  - Streak Milestones (3, 7, 14, 30, 60, 100 days)
  - Volume Milestones (10k, 50k, 100k, 500k lb total)
  - Strength Milestones (1000 lb club, specific lift PRs)
  - Consistency (52 weeks, 104 weeks)

- **Recent Unlocks:**
  - Horizontal scrollable strip of recently earned badges
  - "Just earned!" indicator

**Interaction:**
- Tap badge → detail modal with:
  - Full description
  - Unlock criteria
  - Progress toward next tier (for progressive milestones)
  - Share option

**Navigation:**
- Back button → Log Home

---

#### 4. Weekly Report

**Purpose:** Detailed week-over-week progress analysis.

**Layout:**
- **Header:**
  - "Week of [date range]"
  - Week selector (previous/next arrows)

- **Summary Section:**
  - Workouts completed: X (vs Y last week)
  - Total volume: X lb (vs Y last week, % change)
  - Total sets: X (vs Y last week)
  - Average workout duration: X min
  - Muscle groups trained: list with set counts

- **Comparison Charts:**
  - **Volume by Day:** Bar chart comparing this week vs last week
  - **Muscle Group Distribution:** Pie chart showing volume by muscle group
  - **Workout Frequency:** Days trained this week vs last week

- **Insights:**
  - Auto-generated observations:
    - "You increased your push volume by 15%"
    - "You trained legs twice this week, up from once last week"
    - "You hit a new PR on bench press"
  - Suggestions:
    - "Consider adding another pull workout for balance"
    - "Your leg volume is below target"

- **PRs This Week:**
  - List of personal records achieved
  - Exercise, new max, improvement over previous

- **Next Week Preview:**
  - Suggested focus areas based on recovery and targets
  - "Try adding X sets of [muscle group]"

**Actions:**
- Share report (image/PDF export)
- Archive report

**Navigation:**
- Back button → Log Home
- Week selector arrows → previous/next week's report

---

### Settings Screens

#### 1. Settings Home

**Purpose:** Central hub for app configuration and preferences.

**Layout:**
- Grouped list sections:

1. **My Plan**
   - Training split summary (e.g., "4 days/week, Upper/Lower")
   - Tap → My Plan screen

2. **Account**
   - User name
   - Email (if applicable)
   - Tap → account details/edit

3. **Subscription**
   - Current plan (Free / Pro)
   - Tap → Subscription screen

4. **Notifications**
   - Toggle switches:
     - Workout reminders
     - Rest day reminders
     - Weekly reports
   - Tap → Notifications screen (detailed settings)

5. **Apple Health**
   - Integration status (Connected / Not Connected)
   - Tap → HealthKit Permissions screen

6. **Units**
   - Weight: kg / lbs
   - Height: cm / ft/in
   - Tap → unit preferences

7. **About**
   - App version
   - Terms of Service
   - Privacy Policy
   - Contact Support
   - Rate App
   - Share App

**Navigation:**
- Back button → Log Home (or previous screen)
- Tap section → respective detail screen

---

#### 2. My Plan

**Purpose:** Manage training preferences and workout customization.

**Layout:**
- **Training Configuration:**
  - **Training Split:** Dropdown selector
    - Options: Upper/Lower, Push/Pull/Legs, Full Body, Bro Split, Custom
  - **Days per Week:** Stepper (2-7)
  - **Preferred Duration:** Slider (15-90 min)
  - **Training Goal:** Selector (Strength, Hypertrophy, Endurance, General)
  - **Experience Level:** Selector (Beginner, Intermediate, Advanced)

- **Equipment:**
  - Summary: "X items available"
  - Tap → Equipment Editor screen

- **Workout Preferences (Toggle Switches):**
  - Include circuits/supersets
  - Include timed intervals
  - Include warmup sets
  - Include cooldown/stretching
  - Exercise variability (low/medium/high)

- **Advanced Options:**
  - Volume targets (auto/manual)
  - Progressive overload strategy (weight/reps/sets/frequency)
  - Deload frequency (every 4/6/8 weeks)

**Actions:**
- "Save Changes" button (if edited)
- "Reset to Defaults" button

**Navigation:**
- Back button → Settings Home
- Tap "Equipment" → Equipment Editor
- Changes auto-save or require confirmation

---

#### 3. Equipment Editor

**Purpose:** Manage available equipment across different training locations.

**Layout:**

1. **Location Profiles:**
   - Tabbed or segmented selector:
     - Home Gym
     - Commercial Gym
     - Garage Gym
     - Hotel Gym
     - Custom locations (add/remove)
   - Active location highlighted
   - "Add Location" button

2. **Available Equipment Checklist (Per Location):**
   - Categorized equipment list:

     **Free Weights:**
     - Barbell (checkbox)
     - Dumbbells (checkbox, range selector: 5-100 lb)
     - Kettlebells (checkbox, range selector)
     - Weight Plates (checkbox → Plate Inventory)

     **Bodyweight/Simple:**
     - Pull-up Bar (checkbox)
     - Dip Station (checkbox)
     - Resistance Bands (checkbox, resistance levels)

     **Benches:**
     - Flat Bench (checkbox)
     - Incline Bench (checkbox)
     - Adjustable Bench (checkbox)

     **Racks/Cages:**
     - Squat Rack (checkbox)
     - Power Rack (checkbox)
     - Half Rack (checkbox)

     **Machines:**
     - Cable Machine (checkbox)
     - Leg Press (checkbox)
     - Lat Pulldown (checkbox)
     - Leg Curl/Extension (checkbox)
     - Smith Machine (checkbox)
     - Other (custom entry)

3. **Plate Inventory (For Plate Calculator):**
   - Accessed when "Weight Plates" is checked
   - List of standard plate sizes with quantity inputs:
     - 45 lb × [quantity]
     - 35 lb × [quantity]
     - 25 lb × [quantity]
     - 10 lb × [quantity]
     - 5 lb × [quantity]
     - 2.5 lb × [quantity]
     - (Metric equivalents if using kg)
   - "Add Custom Plate" option
   - Bar weight selector: 45 lb / 35 lb / 20 lb / custom

**Actions:**
- Toggle equipment on/off
- Adjust quantity spinners for plates
- "Save" button (explicit save)

**Navigation:**
- Back button → My Plan
- Tap "Plate Inventory" → plate detail view
- Location tabs → switch between gym profiles

---

#### 4. Subscription

**Purpose:** Manage app subscription and unlock premium features.

**Layout:**
- **Current Plan Status:**
  - Badge: Free / Pro
  - If Pro: expiration/renewal date, manage subscription link

- **Plan Comparison:**
  - Two-column table:

    **Free:**
    - Unlimited workouts
    - Basic tracking
    - 3 saved templates
    - Ads (if applicable)

    **Pro:**
    - Advanced analytics
    - Unlimited templates
    - Apple Watch app
    - Priority support
    - Ad-free
    - Custom exercises
    - Workout history export
    - Live Activity support

- **Pricing:**
  - Monthly: $X.XX/month
  - Annual: $Y.YY/year (save Z%)
  - Lifetime: $ZZZ.ZZ (one-time)

- **Purchase Buttons:**
  - "Subscribe Monthly" (StoreKit 2 integration)
  - "Subscribe Annually" (highlighted/recommended)
  - "Buy Lifetime"

- **Additional Options:**
  - "Restore Purchases" button
  - "Terms of Service" link
  - "Privacy Policy" link
  - Auto-renewable subscription details (required by App Store)

**Integration:**
- StoreKit 2 for in-app purchases
- Receipt validation
- Family Sharing support (if applicable)

**Navigation:**
- Back button → Settings Home
- Tap "Manage Subscription" → iOS subscription management

---

#### 5. HealthKit Permissions

**Purpose:** Configure Apple Health integration.

**Layout:**
- **Integration Status:**
  - Toggle: "Connect to Apple Health"
  - Status indicator: Connected / Not Connected

- **Data Sharing Options (When Connected):**

  **Write Permissions:**
  - Toggle: "Write Workouts"
    - Description: "Save completed workouts to Health app"
  - Toggle: "Write Active Energy"
    - Description: "Record calories burned during workouts"
  - Toggle: "Write Resting Energy" (if applicable)

  **Read Permissions:**
  - Toggle: "Read Body Weight"
    - Description: "Use your latest weight from Health app for calculations"
  - Toggle: "Read Body Composition" (if applicable)
  - Toggle: "Read Heart Rate" (if using for rest timer optimization)

- **Info Section:**
  - "Why we use Health data" explanation
  - Privacy statement
  - Link to Privacy Policy

**Actions:**
- Master toggle → requests HealthKit authorization
- Individual toggles → manage specific permissions
- "Open Health App" button (deeplink to iOS Health app)

**Technical:**
- Uses HealthKit framework
- Handles authorization status: not determined, denied, authorized
- Graceful fallback if denied

**Navigation:**
- Back button → Settings Home

---

#### 6. Notifications

**Purpose:** Manage push notifications and reminders.

**Layout:**
- **Notification Permissions:**
  - Status: Enabled / Disabled
  - If disabled: "Enable Notifications" button → iOS settings deeplink

- **Workout Reminders:**
  - Toggle: "Daily Workout Reminders"
  - Time picker (when enabled): e.g., 9:00 AM
  - Days selector: which days to receive reminders
  - Smart reminders toggle: "Remind me on scheduled training days only"

- **Rest Day Reminders:**
  - Toggle: "Rest Day Check-ins"
  - Description: "Get a reminder to stay on track even on rest days"
  - Time picker

- **Weekly Report:**
  - Toggle: "Weekly Summary Report"
  - Day selector: which day to receive (default: Monday)
  - Time picker

- **Milestone Notifications:**
  - Toggle: "Achievement Unlocked"
  - Description: "Get notified when you earn a new milestone badge"

- **Streak Notifications:**
  - Toggle: "Streak Reminders"
  - Description: "Reminder if you're about to lose your streak"

**Actions:**
- Toggles → enable/disable notifications
- Time pickers → adjust notification times
- Settings sync with UserNotifications framework

**Navigation:**
- Back button → Settings Home

---

### Shared/Modal Screens

#### 1. Exercise Search

**Purpose:** Find and add exercises to workouts.

**Layout:**
- **Search Bar (Top):**
  - Text input: "Search exercises..."
  - Search by exercise name, muscle group, or equipment
  - Voice search button (optional)

- **Filter Chips (Below Search Bar):**
  - Horizontal scrollable chips:
    - Muscle Group: All / Chest / Back / Shoulders / Arms / Legs / Core
    - Equipment: All / Barbell / Dumbbell / Bodyweight / Machine / Cables
    - Difficulty: All / Beginner / Intermediate / Advanced
  - Active filters highlighted in orange accent

- **Exercise List (Scrollable):**
  - Each exercise card shows:
    - Thumbnail image or muscle icon
    - Exercise name
    - Primary muscle group tag
    - Equipment required
    - Difficulty indicator (dots or stars)
  - Tap card → Exercise Detail sheet or add to workout (context-dependent)

- **Quick Actions:**
  - "Create Custom Exercise" button (Pro feature)
  - Favorites filter (star icon)

**Search Behavior:**
- Real-time filtering as user types
- Fuzzy matching for typos
- Recent searches (below search bar when empty)

**Navigation:**
- Back button / dismiss → returns to previous screen
- Tap exercise → Exercise Detail (view mode) or adds to workout (edit mode)

---

#### 2. Plate Calculator (Inline Component)

**Purpose:** Calculate plate loading for barbell exercises.

**Displayed:** Within Exercise Detail sheet when applicable (barbell exercises).

**Layout:**
- **Target Weight Input:**
  - Large number input field
  - Unit toggle (lb / kg)
  - Quick increment buttons (+5, +10, +45)

- **Bar Weight Selector:**
  - Radio buttons or dropdown:
    - 45 lb (Olympic barbell)
    - 35 lb (Women's barbell)
    - 20 lb (Training bar)
    - Custom input

- **Available Plates:**
  - Pulls from Equipment Editor plate inventory
  - Displayed as list or grid

- **Calculation Result:**
  - **Visual Representation:**
    - `[Bar] [45][25][10][5] | [5][10][25][45] [Bar]`
    - Plates illustrated as rectangles with weights labeled
    - Color-coded by plate size
    - Symmetrical display (left and right sides of bar)

  - **Text Summary:**
    - "Plates per side: 1×45 lb, 1×25 lb, 1×10 lb, 1×5 lb"
    - "Total bar weight: 215 lb"

  - **Weight Accuracy:**
    - If exact weight not possible: "Closest: 215 lb (target: 217 lb)"
    - Suggests next achievable weight

- **Empty State:**
  - If no plates in inventory: "Add plates in Equipment Settings"

**Interaction:**
- Input target weight → auto-calculates plate configuration
- Change bar weight → recalculates
- Uses most efficient plate combination (fewest plates)

**Integration:**
- Appears in Exercise Detail sheet
- Used during workout planning and active sessions
- Weight input can be saved directly to exercise set

---

#### 3. Create from Scratch Builder

**Purpose:** Build a custom workout from individual exercises.

**Layout:**
- **Header:**
  - "Create Workout" title
  - "Cancel" button (left)
  - "Start Workout" button (right, disabled until at least 1 exercise added)

- **Workout Name Input:**
  - Text field: "Workout Name" (optional, auto-generates if empty)

- **Current Exercise List:**
  - Displays added exercises in order
  - Each exercise card shows:
    - Exercise name
    - Muscle group icon
    - Sets/reps configuration (editable inline)
    - Remove button (×)
    - Drag handle for reordering
  - Empty state: "Add exercises to get started"

- **Add Exercise Section:**
  - "Add Exercise" button → opens Exercise Search
  - Alternatively: quick add from recent exercises (horizontal scroll)

- **Exercise Configuration (Per Added Exercise):**
  - Sets: stepper or input (1-10)
  - Reps: range input (e.g., "8-10" or fixed "10")
  - Weight: optional input (or "last weight" default)
  - Rest time: dropdown (30s, 60s, 90s, 2m, 3m, custom)

- **Bottom Actions:**
  - "Add Exercise" (primary)
  - "Save as Template" (saves without starting)
  - "Start Workout" (begins Active Session)

**Workflow:**
1. Tap "Add Exercise" → Exercise Search
2. Select exercise → returns to builder with exercise added
3. Configure sets/reps/weight for exercise
4. Repeat to add more exercises
5. Optionally reorder via drag handles
6. Tap "Start Workout" → Active Session

**Navigation:**
- Cancel → confirmation dialog → returns to Workout Home
- Tap "Start Workout" → Active Session with custom workout
- Tap "Save as Template" → prompts for name → saves to templates

---

## Navigation Flows

### Flow 1: First Launch → Onboarding → Workout Home

```
App Launch (First Time)
    ↓
Welcome Screen
    ↓ [Tap "Get Started"]
Experience Level Selection
    ↓ [Select level, tap "Next"]
Training Goal Selection
    ↓ [Select goal, tap "Next"]
Equipment Setup
    ↓ [Check equipment, tap "Next"]
Training Schedule
    ↓ [Set days/week, tap "Next"]
Duration Preference
    ↓ [Set duration, tap "Next"]
Body Weight (Optional)
    ↓ [Enter or skip, tap "Next"]
Ready Screen
    ↓ [Tap "Start Training"]
Workout Home (Workout Tab)
    ↓
[First workout generated based on preferences]
```

---

### Flow 2: Workout Home → Start → Active Session → Summary → Log

```
Workout Home
    ↓ [Tap "Start Workout"]
Active Session Screen
    │
    ├─ [For each exercise]:
    │   ├─ Log sets (weight, reps)
    │   ├─ Rest timer countdown
    │   └─ RiR prompt after last set
    │
    ↓ [Complete all exercises]
Workout Summary Screen
    ├─ Review stats (duration, volume, PRs)
    ├─ Add notes
    └─ [Tap "Done"]
        ↓
Workout Home (updated)
    +
Log Tab (workout appears in Past Workouts)
    +
Body Tab (Recovery view updated)
    +
Targets Tab (progress incremented)
```

---

### Flow 3: Workout Home → Swap → Pick Saved → Start

```
Workout Home
    ↓ [Tap "Swap"]
Swap/Mods Panel (bottom sheet)
    ↓ [Tap "Pick from Saved Templates"]
Saved Templates List
    ↓ [Tap a template]
Workout Detail Screen (with selected template)
    ↓ [Review exercises]
    ↓ [Tap "Start Workout"]
Active Session Screen
    ↓
[Same as Flow 2]
```

---

### Flow 4: Log → Past Workout → Detail

```
Log Tab → Log Home
    ↓ [Scroll to Past Workouts list]
    ↓ [Tap a workout card]
Workout History Detail Screen
    ├─ View full exercise breakdown
    ├─ See PRs achieved
    └─ Review notes

Optional Actions:
    ├─ [Tap "Repeat Workout"] → Workout Detail → Start
    ├─ [Tap "Share"] → Share sheet
    └─ [Tap "Delete"] → Confirmation → deleted

    ↓ [Tap back]
Log Home
```

---

### Flow 5: Settings → My Plan → Equipment Editor

```
Log Tab → Log Home
    ↓ [Tap gear icon (top-right)]
Settings Home
    ↓ [Tap "My Plan"]
My Plan Screen
    ↓ [Tap "Equipment" row]
Equipment Editor Screen
    ├─ Select location profile (Home/Gym/etc.)
    ├─ Check/uncheck available equipment
    ├─ [If "Weight Plates" checked]:
    │   └─ Configure Plate Inventory
    │       ├─ Set quantities for each plate size
    │       └─ Set bar weight
    └─ [Tap "Save" or auto-save]
        ↓
My Plan Screen (updated)
    ↓ [Back]
Settings Home
    ↓ [Back]
Log Home

[Equipment changes now affect workout generation and plate calculator]
```

---

### Flow 6: Deep Link (Share URL) → Workout Detail → Start

```
User receives shared workout URL (via message, email, etc.)
    ↓ [Tap link]
iOS opens IronForge app
    ↓
Deep Link Handler
    ├─ Parses workout ID from URL
    └─ Fetches workout data
        ↓
Workout Detail Screen (with shared workout)
    ├─ Shows exercise list
    ├─ Shows muscle groups, duration, etc.
    └─ "Start Workout" CTA
        ↓ [Tap "Start Workout"]
Active Session Screen
    ↓
[Same as Flow 2]

Alternative:
    ├─ [Tap "Save as Template"] → saves to user's templates
    └─ [Tap back/close] → returns to Workout Home
```

---

## Widget Screens

### Small Widget: Weekly Goal Ring

**Layout:**
- Circular progress ring (orange accent)
- Percentage in center (e.g., "57%")
- "X / Y days" subtitle below ring
- Background: dark theme with subtle gradient

**Interaction:**
- Tap widget → opens IronForge to Log Tab

**Update Frequency:**
- Real-time after each completed workout
- Resets on Monday (start of new week)

---

### Medium Widget: Weekly Goal + Next Workout

**Layout:**
- **Left side:** Weekly goal ring (same as small widget)
- **Right side:**
  - "Next Workout" header
  - Workout name (e.g., "Upper Push")
  - Target muscles strip (icon + percentages)
  - "Start" button (decorative, taps anywhere open app)

**Interaction:**
- Tap widget → opens IronForge to Workout Tab (ready to start)

**Update Frequency:**
- Updates when next workout changes
- Updates after each completed workout

---

## Live Activity

### Active Workout Live Activity

**Purpose:** Display current workout progress on Lock Screen and Dynamic Island.

**Lock Screen Layout:**
- **Top Section:**
  - "IronForge Workout" title
  - Elapsed time (updating live)
  - "Pause" button (interactive)

- **Middle Section:**
  - Current exercise name (large, bold)
  - "Set X of Y" indicator
  - Target: "8-10 reps @ 135 lb"

- **Bottom Section:**
  - Muscle groups trained (icon strip)
  - Progress bar (exercises completed / total)
  - "Next: [Exercise Name]" preview

**Dynamic Island (iPhone 14 Pro+):**
- **Compact:**
  - Exercise abbreviation
  - Set count badge

- **Expanded:**
  - Current exercise name
  - Set X of Y
  - Rest timer countdown (if resting)
  - Elapsed time

**Interactions:**
- Tap to open app to Active Session
- Long press (if supported) → quick actions (pause, end workout)

**Updates:**
- Real-time during workout
- Updates on set completion, exercise transitions, rest timer

**Dismissal:**
- Automatically ends when workout is completed or ended
- User can swipe to dismiss (pauses workout with confirmation)

---

## Apple Watch Screens

### 1. Session Mirror

**Purpose:** Mirror iPhone workout session on Apple Watch for hands-free tracking.

**Layout:**
- **Top:**
  - Elapsed time
  - Heart rate (BPM) with live update

- **Center:**
  - Current exercise name (scrollable if long)
  - Set X of Y indicator
  - Target: "8-10 reps"

- **Set Logging UI:**
  - Large "+" button (increment reps)
  - Current reps count (center)
  - "−" button (decrement reps)
  - Weight display (from iPhone, not editable on watch)
  - "✓ Complete Set" button

- **Bottom:**
  - "Previous Exercise" button (swipe right)
  - "Next Exercise" button (swipe left)

**Interaction:**
- Digital Crown: scroll through exercise details
- Tap + / − : adjust reps
- Tap checkmark: complete set → rest timer appears
- Swipe left/right: navigate exercises

**Data Sync:**
- Real-time sync with iPhone via Watch Connectivity
- Watch can log sets independently if iPhone out of range (syncs when reconnected)

**Haptics:**
- Tap feedback on button presses
- Distinct haptic on set completion
- Timer completion haptic

---

### 2. Rest Timer

**Purpose:** Countdown timer between sets with haptic feedback.

**Layout:**
- **Circular Countdown:**
  - Large circle (similar to iPhone rest timer)
  - Time remaining in center (MM:SS)
  - Progress ring depleting clockwise (orange accent)

- **Controls:**
  - "+15s" button (add 15 seconds)
  - "Skip Rest" button (tap to skip immediately)

**Haptics:**
- Gentle tap every 30 seconds
- 3 taps at 10 seconds remaining
- Strong tap at 0 seconds
- Continuous tap if user doesn't respond (optional)

**Interaction:**
- Auto-starts after completing a set
- Digital Crown: adjust remaining time
- Tap "Skip Rest" → immediately returns to set logging UI
- Tap "+15s" → adds 15 seconds to countdown

**Completion:**
- Haptic + optional sound (if notifications enabled)
- Automatically transitions back to Set Logging UI
- "Rest complete, start next set" message (brief)

---

## Deep Linking & URL Scheme

**Purpose:** Support sharing workouts and navigating via URLs.

**URL Scheme:** `ironforge://`

**Supported Deep Links:**

1. **Workout Detail:**
   - `ironforge://workout/{workoutId}`
   - Opens Workout Detail screen for specified workout

2. **Shared Workout (External):**
   - `https://ironforge.app/workout/{workoutId}`
   - Universal Link → opens app → Workout Detail

3. **Specific Tab:**
   - `ironforge://tab/workout`
   - `ironforge://tab/body`
   - `ironforge://tab/targets`
   - `ironforge://tab/log`

4. **Settings:**
   - `ironforge://settings`
   - `ironforge://settings/subscription`

5. **Exercise Detail:**
   - `ironforge://exercise/{exerciseId}`

**Handling:**
- Validates URL and parameters
- Authenticates if necessary
- Navigates to appropriate screen
- Handles errors gracefully (invalid ID → error message → Workout Home)

---

## Navigation Hierarchy Summary

```
App Launch
├─ First Launch → Onboarding Flow (modal, once)
└─ Returning → Tab Bar Controller

Tab Bar (4 tabs)
├─ Workout Tab
│   ├─ Workout Home (root)
│   ├─ Workout Detail
│   ├─ Active Session
│   ├─ Workout Summary
│   ├─ Exercise Detail (sheet)
│   ├─ Swap/Mods Panel (sheet)
│   ├─ Exercise Search (modal)
│   └─ Create from Scratch Builder (modal)
│
├─ Body Tab
│   ├─ Body Home (root, segmented control)
│   ├─ Recovery View
│   └─ Results View
│
├─ Targets Tab
│   └─ Targets Home (root)
│       └─ Category Breakdown (drill-down)
│
└─ Log Tab
    ├─ Log Home (root)
    ├─ Workout History Detail
    ├─ Milestones
    ├─ Weekly Report
    └─ Settings (gear icon)
        ├─ Settings Home
        ├─ My Plan
        │   └─ Equipment Editor
        │       └─ Plate Inventory
        ├─ Subscription
        ├─ HealthKit Permissions
        └─ Notifications

Modals/Sheets (can appear from multiple contexts)
├─ Exercise Detail (sheet)
├─ Exercise Search (modal/sheet)
├─ Swap/Mods Panel (bottom sheet)
└─ Create from Scratch Builder (modal)

Widgets (Home Screen)
├─ Small: Weekly Goal Ring
└─ Medium: Weekly Goal + Next Workout

Live Activity (Lock Screen / Dynamic Island)
└─ Active Workout Progress

Apple Watch Companion
├─ Session Mirror
└─ Rest Timer
```

---

## Screen Transition Animations

**Navigation Style:**
- **Tab switches:** Fade with slight scale
- **Push navigation:** Standard iOS slide from right
- **Modal presentation:** Slide up from bottom
- **Sheet presentation:** Partial modal with drag-to-dismiss
- **Bottom sheet:** Peek from bottom, backdrop dimming

**Custom Animations:**
- **Workout card → Active Session:** Hero animation (card expands to fill screen)
- **Rest timer appearance:** Scale + fade in, circular countdown animates
- **Body avatar rotation:** Smooth 3D rotation (180° flip)
- **Progress bars/rings:** Animated fill on appearance
- **Milestone unlocks:** Confetti + scale animation

---

## Accessibility Considerations

**VoiceOver:**
- All interactive elements labeled
- Exercise images have descriptive alt text
- Progress indicators announce percentage
- Rest timer countdown announced at intervals

**Dynamic Type:**
- All text respects user font size preferences
- Layouts adapt for larger text sizes

**Color Contrast:**
- Orange accent (#FF6B35) and teal (#2EC4B6) meet WCAG AA standards on dark background
- Recovery heatmap uses patterns in addition to color

**Haptics:**
- Tactile feedback for important actions (set completion, timer end)
- Non-disruptive for users with haptic sensitivity

**Reduce Motion:**
- Respects system setting
- Disables parallax, complex transitions
- Uses cross-fade instead of scale/rotation animations

---

## Summary

This comprehensive UI map covers all 40+ screens across the IronForge iOS app, including:

- **4 main tabs** (Workout, Body, Targets, Log)
- **8-screen onboarding flow**
- **Workout creation and execution** (6 screens/sheets)
- **Recovery tracking and strength analytics** (3 views)
- **Goal tracking** (2 screens)
- **History and achievements** (4 screens)
- **Settings and configuration** (6 screens)
- **Shared modals** (3 screens)
- **Widgets, Live Activities, and Apple Watch companion** (5 additional surfaces)

All navigation flows are documented with clear entry/exit points, supporting deep linking, workout sharing, and seamless transitions between planning, execution, and review phases of the training cycle.
