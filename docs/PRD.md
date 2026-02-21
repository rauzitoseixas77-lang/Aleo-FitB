# IronForge Product Requirements Document

**Version:** 1.0
**Last Updated:** February 11, 2026
**Author:** Product Team
**Status:** Draft

---

## 1. Executive Summary

### 1.1 Product Overview

**IronForge** is an intelligent iOS strength training application that generates personalized workout routines based on user training goals, available equipment, recovery state, and training history. The app adapts workouts dynamically to ensure progressive overload while respecting muscle recovery, enabling users to build strength efficiently and sustainably.

**Brand Identity:**
- **Name:** IronForge
- **Tagline:** "Forge Your Strength"
- **Visual Theme:** Dark UI with orange/amber accent (#FF6B35) and secondary teal (#2EC4B6)
- **Voice:** Empowering, straightforward, evidence-based

### 1.2 Target Market

**Primary Market:**
- Adults aged 18-45 who lift weights 2-6 times per week
- Gym-goers and home gym enthusiasts
- Users seeking structured, science-based training without hiring a personal trainer
- iOS users willing to pay $9.99-14.99/month for premium fitness software

**Secondary Market:**
- Physical therapy patients returning to strength training after injury
- Athletes using strength training as supplemental conditioning
- Fitness enthusiasts tracking multiple training modalities

**Market Size:**
- 60M+ gym members in the US
- 45% of smartphone fitness app users engage with strength training content
- Premium fitness app subscription market growing 25% YoY

### 1.3 Value Proposition

**For strength trainers** who want personalized, adaptive workout programming **without hiring a personal trainer**, IronForge is a **smart workout generation app** that creates optimized training sessions based on your recovery state, training history, and goals. **Unlike** generic workout trackers or static programs, IronForge dynamically adjusts volume, intensity, and exercise selection to maximize progress while preventing overtraining.

**Core Differentiators:**
1. **Recovery-Aware Programming:** Visual muscle recovery heatmap prevents overtraining
2. **Adaptive Intelligence:** Workouts adjust based on performance trends and fatigue
3. **Offline-First Architecture:** Full functionality without internet connectivity
4. **Privacy-Focused:** No tracking without explicit consent, transparent data usage
5. **Professional Design:** Dark theme optimized for gym environments with high contrast

### 1.4 Business Model

**Revenue:**
- Freemium subscription model via StoreKit 2
- Free tier: 1 workout per week, basic logging, limited exercises
- Premium tier: $12.99/month or $99.99/year (23% savings)
  - Unlimited workout generation
  - Full exercise library (500+ exercises)
  - Advanced analytics and reports
  - Apple Watch companion
  - Email weekly/monthly reports
  - Priority support

**Success Metrics:**
- 100K downloads in year 1
- 15% free-to-paid conversion rate
- $25 monthly revenue per paying user (ARPU)
- <5% monthly churn rate
- 4.5+ App Store rating

---

## 2. Personas

### Persona 1: Alex - The Ambitious Beginner

**Demographics:**
- Age: 26
- Occupation: Software Engineer
- Experience: 3 months of strength training
- Frequency: 3x per week
- Location: Home gym with basic equipment

**Goals:**
- Build foundational strength and muscle
- Learn proper exercise form
- Establish consistent training habit
- Lose 15 lbs while gaining muscle

**Pain Points:**
- Overwhelmed by conflicting online advice
- Unsure if they're training hard enough
- Doesn't know which exercises target which muscles
- Worried about injury from poor form

**Motivations:**
- Wants visible progress (aesthetic and strength)
- Enjoys tracking and data
- Values scientific, evidence-based guidance

**Technology:**
- iPhone 14 Pro
- Apple Watch Series 8
- Uses MyFitnessPal, Strava, Headspace

**Quote:** "I want to make sure I'm doing this right from the start. I don't want to waste time on ineffective programs."

---

### Persona 2: Jordan - The Intermediate Lifter

**Demographics:**
- Age: 32
- Occupation: Marketing Manager
- Experience: 3 years consistent training
- Frequency: 4-5x per week
- Location: Commercial gym with full equipment

**Goals:**
- Break through strength plateaus (current: 225lb squat, 275lb deadlift, 185lb bench)
- Improve work capacity and conditioning
- Train around shoulder impingement
- Compete in local powerlifting meet

**Pain Points:**
- Progress has stalled using cookie-cutter programs
- Needs periodization but finds it complex to program
- Shoulder injury limits overhead pressing
- Struggles to balance volume with recovery

**Motivations:**
- Competitive drive (wants to hit 1000lb powerlifting total)
- Enjoys the process and community
- Values auto-regulation and intelligent programming

**Technology:**
- iPhone 15 Pro Max
- Apple Watch Ultra
- Uses Strong app currently, Whoop for recovery

**Quote:** "I know what I'm doing, but I need a program that adapts when life gets hectic or I'm beat up."

---

### Persona 3: Sam - The Advanced Athlete

**Demographics:**
- Age: 29
- Occupation: Physical Therapist
- Experience: 8 years, former college athlete
- Frequency: 6x per week with periodized training
- Location: Home garage gym with full power rack setup

**Goals:**
- Peak for annual powerlifting competition
- Maintain strength while minimizing joint stress
- Experiment with different periodization models
- Track long-term progress trends

**Pain Points:**
- Current apps lack sophisticated periodization
- Needs precise control over volume landmarks
- Wants to track RiR (Reps in Reserve) and autoregulate
- Requires detailed analytics for trend analysis

**Motivations:**
- Intrinsic love of training
- Professional interest (applies training science to patients)
- Pursuit of mastery and optimal performance

**Technology:**
- iPhone 15 Pro
- Apple Watch Series 9
- Uses Excel spreadsheets, considering custom software

**Quote:** "I need a tool that gets out of my way but gives me deep insights into my training trends."

---

### Persona 4: Riley - The Comeback Lifter

**Demographics:**
- Age: 38
- Occupation: Business Owner
- Experience: Trained 10 years, 18 months off due to back injury
- Frequency: 3x per week, rebuilding
- Location: Physical therapy clinic → Home gym transition

**Goals:**
- Safely return to pre-injury strength levels
- Avoid re-aggravating lumbar spine issues
- Rebuild confidence and training habit
- Balance training with demanding work schedule

**Pain Points:**
- Uncertain how much volume is safe
- Exercises that used to work now cause pain
- Psychological fear of re-injury
- Inconsistent schedule requires flexibility

**Motivations:**
- Reclaim physical capability and identity
- Set positive example for children
- Manage stress through training

**Technology:**
- iPhone 14
- No smartwatch
- Used Fitbod before injury, looking for alternatives

**Quote:** "I know my body isn't what it used to be. I need a program that respects my limitations but still challenges me."

---

## 3. User Journeys

### 3.1 Journey: Alex - First Workout (Onboarding)

**Goal:** Complete first generated workout and understand app value

**Steps:**

1. **App Discovery**
   - Downloads IronForge from App Store after seeing YouTube ad
   - Opens app, presented with welcome screen and tagline "Forge Your Strength"

2. **Onboarding Flow**
   - Question 1: "What's your primary goal?" → Selects "Build Muscle & Strength"
   - Question 2: "How experienced are you?" → Selects "Beginner (0-1 year)"
   - Question 3: "How many days per week can you train?" → Selects "3 days"
   - Question 4: "Where do you train?" → Selects "Home Gym"
   - Question 5: "What equipment do you have?" → Checks: Barbell, Dumbbells, Adjustable Bench, Pull-up Bar
   - Question 6: "How long per workout?" → Selects "45-60 minutes"
   - Question 7: "Any injuries or limitations?" → Selects "None"

3. **Profile Creation**
   - Enters name: "Alex"
   - Prompted to enable HealthKit (optional) → Skips for now
   - Prompted to enable notifications → Allows

4. **First Workout Generation**
   - Lands on home screen
   - Sees "Today's Workout" card: "Full Body A - 45 min - 7 exercises"
   - Muscle recovery heatmap shows all muscles green (fresh)
   - Taps "Start Workout"

5. **Workout Execution**
   - Exercise 1: Goblet Squat - 3 sets × 10 reps
   - Watches form video (embedded, 15 seconds)
   - Logs set 1: 25 lbs × 10 reps, RiR: 3
   - Rest timer starts automatically (90 seconds)
   - Logs set 2 and 3
   - Moves to next exercise (Dumbbell Bench Press)

6. **Workout Completion**
   - Completes all 7 exercises in 52 minutes
   - Sees workout summary: Total Volume: 5,850 lbs, Duration: 52:34
   - Muscle groups worked: Chest, Quads, Glutes highlighted on heatmap
   - Prompted to rate workout difficulty (1-5 scale) → Rates 3 (Moderate)
   - Returns to home screen, sees streak badge: "1-day streak!"

7. **Post-Workout Exploration**
   - Navigates to Log tab
   - Sees workout logged with all sets
   - Navigates to Recovery tab
   - Sees muscle heatmap now shows chest, quads, glutes as red (fatigued)
   - Sees next workout preview: "Full Body B - Tomorrow is rest, next workout: Thursday"

8. **Premium Prompt**
   - After 1 week (3 workouts), sees banner: "Unlock unlimited workouts - Start 7-day free trial"

**Success Criteria:**
- Alex completes first workout without confusion
- Alex understands workout was personalized (equipment-based)
- Alex sees value in rest timers and logging interface
- Alex returns for second workout

---

### 3.2 Journey: Jordan - Weekly Training Block

**Goal:** Complete a full training week with intelligent adaptation

**Steps:**

1. **Monday - Push Day**
   - Opens app Monday 6:00 AM
   - Sees generated "Push (Chest Focus) - 70 min - 9 exercises"
   - Reviews exercise list, notices it includes variations they haven't done (Incline DB Press instead of Flat)
   - Checks "Why this workout?" tooltip: "Chest is fully recovered. Adding incline variation for upper pec development."
   - Starts workout at gym
   - Logs all sets with Apple Watch companion
   - During set 4 of Overhead Press, shoulder feels tweaky
   - Taps "Exercise Issues" → "Joint Pain - Shoulder"
   - App suggests alternatives: Landmine Press, High Incline Press
   - Swaps to Landmine Press, completes workout
   - Rates workout 4/5 (Challenging)

2. **Tuesday - Pull Day**
   - Opens app Tuesday 5:30 AM
   - Sees "Pull (Back Focus) - 65 min - 8 exercises"
   - Notices app excluded overhead pulling (accommodating shoulder issue)
   - Starts workout, feeling good
   - On Barbell Rows, hits 185 lbs × 8 (previous PR was 185 × 6)
   - App auto-detects PR, shows celebration animation
   - Completes workout, feeling strong
   - Rates 4/5

3. **Wednesday - Rest Day**
   - Opens app Wednesday evening
   - Sees message: "Rest day - Next workout: Thursday (Legs)"
   - Checks Recovery tab: Upper body still orange/yellow (recovering), legs fully green
   - Reviews Log tab: Weekly progress bar shows 2/4 workouts complete
   - Sees notification: "Jordan, you're on pace for a 4-workout week. Keep it up!"

4. **Thursday - Leg Day (Modified)**
   - Opens app Thursday 6:00 PM (later than usual)
   - Sees "Legs (Quad Focus) - 75 min - 9 exercises"
   - Realizes they only have 50 minutes before gym closes
   - Taps "Modify Workout" → "Shorter Duration" → Selects "45-50 min"
   - App instantly regenerates: "Legs (Quad Focus) - 48 min - 6 exercises"
   - Reduced accessories, kept main lifts
   - Starts workout, very fatigued from work stress
   - On Squat set 2, only hits 205 × 6 instead of prescribed 205 × 8
   - Logs actual reps, marks RiR: 1 (almost failure)
   - Next set auto-adjusts: 195 × 8 (10 lbs lighter)
   - Completes modified workout in 49 minutes
   - Rates 5/5 (Very Challenging) - indicates high fatigue

5. **Friday - Adaptive Recovery**
   - Opens app Friday 5:30 AM
   - Expects upper body day
   - Instead sees: "Active Recovery Recommended - You've accumulated high fatigue"
   - Explanation: "Based on Thursday's session and weekly volume, we recommend light activity today. Next full workout: Saturday"
   - Options: Accept recommendation, Override with workout
   - Jordan trusts the system, takes rest day
   - Checks recovery heatmap: Legs very red, upper body yellow

6. **Saturday - Push Day (Adjusted)**
   - Opens app Saturday 9:00 AM
   - Sees "Push (Shoulder Focus) - 60 min - 7 exercises"
   - Notices volume is slightly reduced from Monday
   - Continues avoiding overhead pressing
   - Completes workout, feels recovered
   - Rates 3/5 (Moderate)

7. **Sunday - Weekly Review**
   - Opens app Sunday
   - Navigates to Log tab
   - Sees "Weekly Summary" card:
     - 4 workouts completed (goal: 4-5) ✓
     - 24,850 lbs total volume (+8% vs last week)
     - Squat: 225 lbs × 5 (new 5RM)
     - Bench: 185 lbs × 7 (PR)
     - Deadlift: 275 lbs × 5
   - Sees milestone badge unlocked: "100,000 Total Pounds Moved"
   - Receives email: "Jordan's Weekly Report" with charts and insights

**Success Criteria:**
- Jordan completes 4 workouts with intelligent adaptation
- App successfully modifies workout duration on-the-fly
- App detects fatigue and recommends recovery
- Jordan trusts the adaptive recommendations
- Jordan sees measurable progress in weekly summary

---

### 3.3 Journey: Sam - Competition Prep Peak Week

**Goal:** Execute precise peak week before powerlifting meet

**Steps:**

1. **Week 12 of 16 (Volume Peak)**
   - Sam has been running "Powerlifting - Advanced" program
   - Opens app, sees current block: "Accumulation Block - Week 4/4"
   - Today: "Squat Focus - 85 min - Competition lifts + accessories"
   - Prescribed: Squat 365 × 3, 3 sets (RPE 8)
   - Logs all sets with precise RiR tracking (RiR 2 = RPE 8)
   - Total volume: 32,400 lbs (highest week yet)
   - Uses Notes feature to log: "Knee sleeves felt tight, may need to adjust"

2. **Week 13 (Deload)**
   - App automatically transitions to "Deload Week"
   - Volume reduced 40%, intensity maintained
   - Squat: 365 × 2, 2 sets (instead of 3 × 3)
   - Sam feels fresh by end of week
   - Reviews analytics: Fatigue dissipating, readiness increasing

3. **Week 14 (Intensification Block)**
   - App transitions to "Intensification - Week 1/2"
   - Volume drops further, intensity increases
   - Squat: 385 × 2, 2 sets (RPE 8.5)
   - Sam hits smooth doubles
   - Logs: "Speed felt great, ready for heavier loads"

4. **Week 15 (Peak Week - Heavy Singles)**
   - App generates: "Squat - Heavy Single (RPE 9)"
   - Prescribed: Work up to 405 × 1
   - Sam hits 405 cleanly, logs RiR: 1
   - App asks: "Attempt heavier opener test?" → Yes
   - Sam hits 415 × 1 (meet opener confirmed)
   - Similar process for Bench (245 × 1) and Deadlift (455 × 1)
   - Reviews opener attempts: Squat 415, Bench 245, Deadlift 455

5. **Week 16 (Meet Week - Taper)**
   - Monday: Light technique work (50% loads, 2 × 3)
   - Wednesday: Openers rehearsal (415 squat, 245 bench, 455 deadlift)
   - Friday: Rest day before Saturday meet
   - Sam reviews 16-week trend charts:
     - Squat estimated 1RM: 425 → 465 (+40 lbs)
     - Bench estimated 1RM: 225 → 265 (+40 lbs)
     - Deadlift estimated 1RM: 405 → 485 (+80 lbs)
     - Total: 1055 → 1215 (+160 lbs projected)

6. **Meet Day (External)**
   - Sam competes, hits:
     - Squat: 415 / 435 / 455
     - Bench: 245 / 260 / 270 (PR)
     - Deadlift: 455 / 485 / 500 (PR)
     - Total: 1225 lbs

7. **Post-Meet Logging**
   - Sam creates custom workout: "Competition - Powerlifting Meet"
   - Logs all 9 attempts with actual weights
   - App updates PRs automatically
   - App suggests: "Start Recovery Block - 2 weeks low intensity"
   - Sam reviews entire 16-week program in analytics view

**Success Criteria:**
- Sam executes periodized program without manual spreadsheets
- App accurately progresses through accumulation → intensification → peak → taper
- Sam trusts app's auto-regulation based on RiR data
- Sam hits meet PRs, validating program effectiveness
- Sam can review entire training cycle with detailed analytics

---

### 3.4 Journey: Riley - Returning from Injury

**Goal:** Safely rebuild strength over 12 weeks

**Steps:**

1. **Week 1 - Re-onboarding**
   - Riley reinstalls IronForge after 18 months away
   - Opens app, sees returning user flow: "Welcome back! Update your profile?"
   - Updates experience level: Advanced → Intermediate (post-injury)
   - Adds limitation: "Lower Back Pain - Lumbar Spine" with severity: Moderate
   - Sets conservative frequency: 3 days/week (down from previous 5)
   - Sets duration: 45 minutes (down from 75)

2. **First Workout Back**
   - Generated workout: "Full Body A - 45 min - Injury-Safe Progressions"
   - Notices app excluded: Deadlifts, Bent Rows, Good Mornings (all lumbar-loaded)
   - Includes instead: Trap Bar Deadlift (elevated), Cable Rows, Single-Leg RDLs
   - Feels nervous starting first set of Trap Bar DL (95 lbs)
   - Completes set, no pain
   - Logs RiR: 5 (very easy, being cautious)
   - App asks: "Was this weight appropriate?" → Yes
   - Completes workout, rates 2/5 (Easy)
   - Logs note: "Back felt okay, no pain. Maybe 7/10 confidence."

3. **Week 2-3 - Building Confidence**
   - Workouts progressively increase load
   - Trap Bar DL: 95 → 115 → 135 lbs over 6 sessions
   - Riley logs confidence notes: "8/10 confidence now"
   - Recovery heatmap shows lower back stays yellow (monitoring status)
   - No workouts trigger red/fatigued state for lower back (conservative loading)

4. **Week 4 - Testing Boundaries**
   - Workout includes: Goblet Squat 3 × 12
   - Riley feels strong, increases weight to 65 lbs
   - Logs set 1: 65 × 12, RiR 3
   - Next day, lower back feels tight (4/10 pain, not injury)
   - Opens app, sees recovery heatmap: Lower back red
   - Next workout auto-adjusts: Removes squats, adds leg press
   - Riley appreciates the adaptation

5. **Week 8 - Milestone**
   - Riley hits Trap Bar DL: 185 × 8 (pre-injury this was warm-up weight)
   - App shows milestone: "50% of Pre-Injury Strength Restored"
   - Feels emotional seeing progress tracked
   - Reviews strength trend chart: Linear progress, no setbacks

6. **Week 12 - Expansion**
   - Riley feels confident, modifies injury setting: Moderate → Mild
   - App re-introduces: Conventional Deadlift (light), Barbell Rows
   - First conventional deadlift: 135 × 8 (very light)
   - Completes without pain
   - Logs: "It's been 18 months. This felt amazing."
   - Reviews 12-week summary:
     - 36 workouts completed (100% adherence)
     - 0 injury setbacks
     - Main lifts recovering: Squat 65%, Deadlift 58%, Bench 85% (upper body less affected)

7. **Week 16 - New Normal**
   - Riley now training 4 days/week
   - Injury status updated to "Previous Injury - Monitoring"
   - Workouts include full exercise variety with smart progressions
   - Subscribes to Premium annual plan ($99.99/year)
   - Leaves 5-star review: "IronForge helped me come back from injury safely. I trust this app with my body."

**Success Criteria:**
- Riley rebuilds strength without re-injury
- App intelligently excludes and reintroduces exercises based on injury status
- Riley feels supported and gains confidence progressively
- Riley achieves 12-week adherence with zero setbacks
- Riley converts to long-term premium subscriber

---

## 4. Epics

### Epic 1: User Onboarding & Profile
Initial setup, account creation, training preferences, injury/limitation tracking

### Epic 2: Smart Workout Generation
Algorithm that creates personalized workouts based on training plan, recovery state, equipment, preferences, history

### Epic 3: Workout Execution & Logging
Real-time workout interface with set logging, rest timers, RiR tracking, exercise swapping, workout rating

### Epic 4: Exercise Library
Comprehensive database of 500+ exercises with videos, instructions, muscle targeting, equipment requirements, difficulty ratings

### Epic 5: Muscle Recovery System
Visual body heatmap showing muscle group fatigue/freshness, influences workout generation

### Epic 6: Training Plan Management
Pre-built and custom training plans (splits, periodization, goal-based programs)

### Epic 7: Workout Modification Tools
Daily mods panel: adjust duration, swap muscle groups, select saved workouts, swap exercises

### Epic 8: Saved Workouts & Templates
User-saved workout library, on-demand templates, create-from-scratch workout builder

### Epic 9: Workout Log & History
Historical workout view, calendar, exercise history, set-by-set trends, search/filter

### Epic 10: Progress Tracking & Analytics
Strength trends, volume tracking, PR detection, estimated 1RM calculations, weekly/monthly summaries

### Epic 11: Streaks, Milestones & Badges
Workout streak tracking, milestone achievements (volume, consistency, PRs), badge collection

### Epic 12: HealthKit Integration
Write completed workouts to HealthKit, read body composition metrics (weight, body fat), sync active energy

### Epic 13: Apple Watch Companion
Mirror workout to watch, log sets from wrist, heart rate monitoring, haptic rest timer alerts

### Epic 14: Home Screen Widgets
WidgetKit widgets showing today's workout, weekly progress, recovery status, streak count

### Epic 15: Live Activities
ActivityKit integration for real-time workout progress on lock screen and Dynamic Island

### Epic 16: Settings & Preferences
Account settings, units (lbs/kg), timer preferences, notification settings, theme customization, accessibility

### Epic 17: Subscription Management
StoreKit 2 implementation, free vs premium tiers, paywall, restore purchases, subscription status

### Epic 18: Backend Services
User accounts, cloud sync, workout sharing, email reports (weekly/monthly), share link generation

### Epic 19: Plate Calculator
Barbell loading calculator showing optimal plate combinations for target weight

### Epic 20: Exercise Notes & Media
Per-exercise notes, attach photos/videos to sets, log form checks, track pain/discomfort

### Epic 21: Warm-up & Cool-down
Auto-generated warm-up sets, mobility routines, cool-down stretches

### Epic 22: Exercise Form Videos
Embedded video player, short-form technique demos, side/front angles, slow-motion key positions

### Epic 23: Workout Sharing & Social
Generate shareable workout links, view community workouts, follow other users (V2)

### Epic 24: AI Coaching Suggestions
Intelligent recommendations for exercise substitutions, volume adjustments, deload timing (V2)

### Epic 25: Accessibility Features
VoiceOver support, Dynamic Type, high contrast mode, reduced motion, voice logging (V2)

---

## 5. User Stories with Acceptance Criteria

### Epic 1: User Onboarding & Profile

#### Story 1.1: Initial Onboarding Flow
**As a** new user
**I want to** complete a guided onboarding questionnaire
**So that** the app can generate personalized workouts from day one

**Acceptance Criteria:**
- **Given** I open IronForge for the first time
- **When** I tap "Get Started"
- **Then** I see a multi-step questionnaire with progress indicator (e.g., "Step 2 of 7")
- **And** questions include: primary goal, experience level, training frequency, training location, available equipment, workout duration, injuries/limitations
- **And** I can navigate forward/backward through questions
- **And** all responses are saved and used for workout generation
- **And** I land on the home screen with a generated workout upon completion

#### Story 1.2: Injury/Limitation Tracking
**As a** user with physical limitations
**I want to** specify injuries or pain areas
**So that** the app excludes exercises that aggravate those areas

**Acceptance Criteria:**
- **Given** I am on the onboarding or profile screen
- **When** I select "Add Injury/Limitation"
- **Then** I see a searchable list of common issues (e.g., "Lower Back Pain", "Shoulder Impingement", "Knee Tendinitis")
- **And** I can select body region from a visual diagram
- **And** I can specify severity (Mild, Moderate, Severe)
- **And** workout generation excludes exercises that load that region (based on severity)
- **And** I see a tooltip explaining which exercise categories are affected

#### Story 1.3: Equipment Selection
**As a** home gym user
**I want to** specify my available equipment
**So that** generated workouts only include exercises I can perform

**Acceptance Criteria:**
- **Given** I am setting up my profile
- **When** I reach the equipment selection screen
- **Then** I see categories: Barbells, Dumbbells, Machines, Bodyweight, Cables, Other
- **And** I can check/uncheck individual items (e.g., "Adjustable Bench", "Pull-up Bar", "Resistance Bands")
- **And** I can select "Full Commercial Gym" to auto-select all equipment
- **And** equipment selections persist and can be updated in Settings
- **And** workout generation only uses exercises compatible with selected equipment

---

### Epic 2: Smart Workout Generation

#### Story 2.1: Daily Workout Generation
**As a** user opening the app
**I want to** see a personalized workout generated for today
**So that** I don't have to think about what to train

**Acceptance Criteria:**
- **Given** I open IronForge on a training day
- **When** I land on the home screen
- **Then** I see "Today's Workout" card with workout name, duration estimate, exercise count
- **And** workout is generated based on: current training split day, muscle recovery state, equipment availability, training history
- **And** generation completes in <500ms
- **And** I see a brief explanation tooltip: "Why this workout?" with 1-2 sentence rationale

#### Story 2.2: Recovery-Based Adaptation
**As a** user with fatigued muscles
**I want** the app to adjust workout selection based on recovery state
**So that** I avoid overtraining muscle groups

**Acceptance Criteria:**
- **Given** my muscle recovery heatmap shows chest and shoulders as red (high fatigue)
- **When** the app generates today's workout
- **Then** it prioritizes fresh muscle groups (e.g., legs, back)
- **And** if upper body is scheduled, it reduces volume or swaps to less fatigued muscles
- **And** the "Why this workout?" tooltip mentions recovery state (e.g., "Chest needs recovery, focusing on back today")

#### Story 2.3: Progressive Overload
**As a** consistent user
**I want** workouts to progressively increase difficulty
**So that** I continue making strength gains

**Acceptance Criteria:**
- **Given** I have completed the same workout type 3+ times
- **When** the app generates that workout again
- **Then** it increases difficulty through: +5-10 lbs on main lifts, +1 rep per set, +1 set, or reduced rest time
- **And** progression is individualized per exercise based on my performance history
- **And** if I failed to complete prescribed reps in previous session, weight stays the same or decreases

---

### Epic 3: Workout Execution & Logging

#### Story 3.1: Start Workout Flow
**As a** user ready to train
**I want to** start a workout with one tap
**So that** I can begin training immediately

**Acceptance Criteria:**
- **Given** I see today's generated workout
- **When** I tap "Start Workout"
- **Then** I enter workout execution mode with first exercise displayed
- **And** I see exercise name, target sets × reps, suggested weight (if history exists)
- **And** I see embedded form video thumbnail
- **And** workout timer starts automatically

#### Story 3.2: Log Exercise Set
**As a** user during a workout
**I want to** quickly log each set with weight, reps, and RiR
**So that** the app tracks my performance

**Acceptance Criteria:**
- **Given** I am on an exercise screen during a workout
- **When** I complete a set
- **Then** I see input fields for: Weight (lbs/kg), Reps, RiR (0-5 scale with tooltips)
- **And** previous set values auto-populate for quick editing
- **And** I tap "Log Set" to save
- **And** a rest timer starts automatically (default 90-180s based on exercise type)
- **And** I can edit or delete logged sets before moving to next exercise

#### Story 3.3: Rest Timer
**As a** user between sets
**I want** an automatic rest timer with alerts
**So that** I rest consistently without watching the clock

**Acceptance Criteria:**
- **Given** I log a set during a workout
- **When** the set is saved
- **Then** a countdown timer starts (e.g., "Rest: 1:30")
- **And** timer is displayed prominently on screen
- **And** at 10 seconds remaining, I see a visual countdown (10, 9, 8...)
- **And** at 0 seconds, I hear a haptic/audio alert (if enabled)
- **And** I can skip or add time to the timer (+15s / -15s buttons)
- **And** timer persists if I switch exercises or leave the app

#### Story 3.4: Exercise Swap During Workout
**As a** user who can't perform a prescribed exercise
**I want to** swap it for an alternative mid-workout
**So that** I can continue training without disruption

**Acceptance Criteria:**
- **Given** I am viewing an exercise during a workout
- **When** I tap "Swap Exercise"
- **Then** I see a list of alternative exercises targeting the same muscle group with same equipment
- **And** alternatives are ranked by similarity (e.g., "Similar: Dumbbell Bench Press", "Variation: Incline Barbell Press")
- **And** I can tap an alternative to replace the current exercise
- **And** the swap is logged for future workout generation (app learns preferences)

#### Story 3.5: Complete Workout
**As a** user finishing a workout
**I want to** review my performance and log completion
**So that** the workout is saved to my history

**Acceptance Criteria:**
- **Given** I finish the last exercise of a workout
- **When** I tap "Complete Workout"
- **Then** I see a summary screen with: total duration, total volume (lbs moved), exercises completed, PRs achieved (if any)
- **And** I am prompted to rate workout difficulty (1-5 scale: Very Easy, Easy, Moderate, Hard, Very Hard)
- **And** I can add a text note (optional)
- **And** workout is saved to my log
- **And** muscle recovery heatmap updates to reflect worked muscle groups
- **And** I return to home screen with next workout preview

---

### Epic 4: Exercise Library

#### Story 4.1: Browse Exercise Library
**As a** user exploring exercises
**I want to** browse the full exercise database
**So that** I can learn new movements and variations

**Acceptance Criteria:**
- **Given** I navigate to the Exercise Library tab
- **When** the screen loads
- **Then** I see a searchable list of 500+ exercises
- **And** I can filter by: muscle group, equipment type, difficulty, exercise type (compound/isolation)
- **And** exercises display: name, thumbnail image, primary muscles, equipment required
- **And** list is sortable by: name (A-Z), popularity, recently added

#### Story 4.2: Exercise Detail View
**As a** user reviewing an exercise
**I want to** see detailed instructions and form video
**So that** I can perform the movement correctly

**Acceptance Criteria:**
- **Given** I tap an exercise from the library
- **When** the detail screen loads
- **Then** I see: exercise name, embedded form video (15-30s loop), written instructions (setup, execution, key cues)
- **And** I see visual muscle map highlighting primary (solid) and secondary (faded) muscles worked
- **And** I see equipment required, difficulty rating (Beginner/Intermediate/Advanced)
- **And** I can tap "Add to Workout" to insert into current or saved workout
- **And** I can tap "View History" to see my past performance logs for this exercise

---

### Epic 5: Muscle Recovery System

#### Story 5.1: View Recovery Heatmap
**As a** user planning my next workout
**I want to** see which muscle groups are recovered or fatigued
**So that** I can train intelligently

**Acceptance Criteria:**
- **Given** I navigate to the Recovery tab or view home screen widget
- **When** the heatmap loads
- **Then** I see a front and back body avatar with muscle groups color-coded:
  - Green: Fully recovered (>48 hours since trained)
  - Yellow: Partially recovered (24-48 hours)
  - Orange: Still fatigued (12-24 hours)
  - Red: Recently trained (<12 hours)
- **And** I can tap a muscle group to see: last trained date/time, volume accumulated, estimated recovery time
- **And** heatmap updates automatically after logging workouts

#### Story 5.2: Recovery Influences Workout
**As a** user with unbalanced recovery
**I want** workout generation to prioritize fresh muscles
**So that** I maintain balanced training and avoid overuse

**Acceptance Criteria:**
- **Given** my recovery heatmap shows legs fully green and upper body mostly red/orange
- **When** a new workout is generated
- **Then** the app prioritizes leg exercises or suggests a lower body focus day
- **And** if training split dictates upper body, volume is reduced or less fatiguing exercises are selected
- **And** workout explanation mentions recovery state: "Legs are fresh, upper body needs rest"

---

### Epic 6: Training Plan Management

#### Story 6.1: Select Pre-Built Training Plan
**As a** user choosing a program
**I want to** select from pre-built training plans
**So that** I follow a structured, goal-specific program

**Acceptance Criteria:**
- **Given** I navigate to Settings → Training Plan
- **When** I tap "Browse Programs"
- **Then** I see categorized plans:
  - Beginner: Full Body 3x/week, Upper/Lower 4x/week
  - Intermediate: Push/Pull/Legs 5-6x/week, PHUL, PHAT
  - Advanced: Powerlifting (4-day), Bodybuilding Split (6-day), Powerbuilding
  - Specialized: Hypertrophy Focus, Strength Focus, Athletic Performance
- **And** each plan shows: description, training frequency, duration, experience level required
- **And** I can preview a sample week before committing
- **And** selecting a plan updates all future workout generation logic

#### Story 6.2: Customize Training Split
**As an** advanced user
**I want to** customize my training split and periodization
**So that** the program fits my specific goals and schedule

**Acceptance Criteria:**
- **Given** I am on the Training Plan screen
- **When** I tap "Custom Plan"
- **Then** I can configure:
  - Split type (Full Body, Upper/Lower, PPL, Bro Split, Custom)
  - Training days per week (2-7)
  - Session duration (30-120 minutes)
  - Primary goal (Strength, Hypertrophy, Power, Endurance)
  - Periodization model (Linear, Undulating, Block, Auto-Regulated)
  - Exercise preferences (Compound focus, Include isolation, Circuits/Supersets)
- **And** app generates workouts following my custom configuration
- **And** I can edit settings at any time without losing history

---

### Epic 7: Workout Modification Tools

#### Story 7.1: Modify Workout Duration
**As a** user with limited time
**I want to** shorten today's workout
**So that** I can still train effectively in the time available

**Acceptance Criteria:**
- **Given** I see today's generated workout (e.g., 75 minutes)
- **When** I tap "Modify" → "Adjust Duration"
- **Then** I see a slider or preset options (30 / 45 / 60 / 75 / 90 min)
- **And** I select a shorter duration (e.g., 45 min)
- **And** workout regenerates in <500ms with reduced exercises or sets
- **And** core compound lifts are prioritized, accessories are removed first
- **And** regenerated workout displays new duration and exercise count

#### Story 7.2: Swap Target Muscle Group
**As a** user with sore muscles
**I want to** swap today's target muscle groups
**So that** I train a different area without manually creating a workout

**Acceptance Criteria:**
- **Given** today's workout is "Chest & Triceps"
- **When** I tap "Modify" → "Swap Muscles"
- **Then** I see alternative muscle group combinations based on my recovery state and training split
- **And** options might include: "Back & Biceps", "Legs (Quad Focus)", "Shoulders & Abs"
- **And** I select an alternative
- **And** a new workout generates immediately using the swapped muscle groups
- **And** workout history reflects that I chose an alternative (for tracking adherence to split)

#### Story 7.3: Select Saved Workout
**As a** user who wants to repeat a favorite workout
**I want to** choose from my saved workouts
**So that** I can perform a known routine

**Acceptance Criteria:**
- **Given** I have saved workouts in my library
- **When** I tap "Modify" → "Choose Saved Workout"
- **Then** I see a list of my saved workouts with: name, last performed date, exercises, duration
- **And** I can tap one to load it as today's workout
- **And** the workout still logs normally and affects recovery tracking

---

### Epic 8: Saved Workouts & Templates

#### Story 8.1: Save Current Workout
**As a** user who enjoyed today's workout
**I want to** save it for future use
**So that** I can repeat it easily

**Acceptance Criteria:**
- **Given** I complete or view a workout
- **When** I tap "Save Workout"
- **Then** I am prompted to name the workout (default: "Chest & Triceps - Feb 11")
- **And** workout is saved to "My Saved Workouts" with all exercises, sets, reps, weights
- **And** I can access it from the Saved Workouts library

#### Story 8.2: Create Workout from Scratch
**As an** advanced user
**I want to** build a custom workout manually
**So that** I can program specific exercises and rep schemes

**Acceptance Criteria:**
- **Given** I navigate to Saved Workouts → "Create New"
- **When** I tap "Start from Scratch"
- **Then** I see a blank workout builder
- **And** I can add exercises by searching the exercise library
- **And** for each exercise, I can specify: sets, reps (or rep range), suggested weight, rest time, RiR target
- **And** I can reorder exercises via drag-and-drop
- **And** I can add supersets or circuits by grouping exercises
- **And** I tap "Save" to add to my library with a custom name

#### Story 8.3: Browse On-Demand Templates
**As a** user seeking variety
**I want to** access pre-made workout templates
**So that** I can try new routines

**Acceptance Criteria:**
- **Given** I navigate to Saved Workouts → "Templates"
- **When** the screen loads
- **Then** I see categories of templates:
  - Classic Programs: 5x5 Squat, German Volume Training
  - Quick Workouts: 20-Minute AMRAP, EMOM Circuits
  - Specialized: Travel Workouts (minimal equipment), Pump Sessions (high volume)
- **And** I can preview exercises in each template
- **And** I can load a template as today's workout or save to my library

---

### Epic 9: Workout Log & History

#### Story 9.1: View Workout History
**As a** user tracking progress
**I want to** see a calendar view of all logged workouts
**So that** I can review my training consistency

**Acceptance Criteria:**
- **Given** I navigate to the Log tab
- **When** the screen loads
- **Then** I see a scrollable calendar with dots/icons indicating training days
- **And** days with workouts show a colored indicator (e.g., green dot)
- **And** I can tap a day to view that workout's summary
- **And** I can filter by date range (Last 7 Days, Last Month, Last 3 Months, All Time)

#### Story 9.2: View Exercise History
**As a** user tracking an individual exercise
**I want to** see all past logs for a specific movement
**So that** I can identify trends and plan progression

**Acceptance Criteria:**
- **Given** I am viewing an exercise in the library or during a workout
- **When** I tap "View History"
- **Then** I see a reverse-chronological list of all logged instances with: date, sets × reps × weight, RiR, total volume
- **And** I see a line chart showing weight progressed over time
- **And** I see calculated metrics: estimated 1RM, average RiR, total volume per session
- **And** I can tap a specific session to view full workout context

---

### Epic 10: Progress Tracking & Analytics

#### Story 10.1: Strength Trend Charts
**As a** user making gains
**I want to** see visual charts of my strength progress
**So that** I can celebrate improvements and identify stalls

**Acceptance Criteria:**
- **Given** I navigate to Log → Analytics
- **When** I view the Strength Trends section
- **Then** I see line charts for main lifts (Squat, Bench, Deadlift, Overhead Press) showing:
  - Max weight × reps over time
  - Estimated 1RM trend
  - Volume per week
- **And** I can toggle between different time ranges (1 Month, 3 Months, 6 Months, 1 Year, All Time)
- **And** I can tap "Add Exercise" to track other movements

#### Story 10.2: PR Detection
**As a** user hitting personal records
**I want** the app to automatically detect and celebrate PRs
**So that** I feel motivated and recognize achievements

**Acceptance Criteria:**
- **Given** I log a set with weight × reps that exceeds any previous performance
- **When** the set is saved
- **Then** I see an animated celebration (e.g., "New PR! 225 lbs × 8")
- **And** the PR is tagged in my workout log with a badge
- **And** PR appears in my milestone feed
- **And** I can filter workout history to show only PR sessions

#### Story 10.3: Weekly Summary
**As a** user reviewing my week
**I want to** see a summary of training volume and consistency
**So that** I can track adherence to my plan

**Acceptance Criteria:**
- **Given** I navigate to Log → Weekly Summary
- **When** the screen loads
- **Then** I see the current week's stats:
  - Workouts completed vs. planned (e.g., 4/5)
  - Total volume (lbs moved)
  - Total training time
  - Muscle groups trained (visual heatmap)
  - Notable PRs or milestones
- **And** I can swipe to view previous weeks
- **And** I can share the summary as an image or link

---

### Epic 11: Streaks, Milestones & Badges

#### Story 11.1: Workout Streak Tracking
**As a** user building consistency
**I want to** see my current workout streak
**So that** I stay motivated to maintain it

**Acceptance Criteria:**
- **Given** I have completed workouts on consecutive scheduled training days
- **When** I view the home screen or Log tab
- **Then** I see "X-day streak" with a fire icon
- **And** streak increments only on days I complete a workout (rest days don't break it)
- **And** if I miss a planned workout, streak resets to 0
- **And** I see my longest streak record (e.g., "Best: 23 days")

#### Story 11.2: Milestone Achievements
**As a** user reaching training milestones
**I want to** receive achievement notifications
**So that** I feel recognized for progress

**Acceptance Criteria:**
- **Given** I cross a milestone threshold (e.g., 100,000 lbs total volume moved)
- **When** the milestone is detected
- **Then** I see an in-app notification with badge graphic
- **And** milestone appears in a dedicated Achievements section
- **And** milestones include:
  - Volume: 10K, 50K, 100K, 500K, 1M lbs moved
  - Consistency: 7-day, 30-day, 90-day, 365-day streak
  - Strength: Join 1000 lb club (squat + bench + deadlift), 2× bodyweight squat, etc.
  - Workouts: 10, 50, 100, 500 total workouts logged

#### Story 11.3: Badge Collection
**As a** gamification-motivated user
**I want to** collect achievement badges
**So that** I have visual representation of accomplishments

**Acceptance Criteria:**
- **Given** I earn milestones and achievements
- **When** I navigate to Profile → Badges
- **Then** I see a grid of unlocked badges (colored) and locked badges (grayscale silhouettes)
- **And** I can tap a badge to see unlock criteria and date earned
- **And** rare badges have special animations or visual effects

---

### Epic 12: HealthKit Integration

#### Story 12.1: Write Workouts to HealthKit
**As an** Apple ecosystem user
**I want** my workouts synced to HealthKit/Apple Fitness
**So that** my activity rings close and data centralizes

**Acceptance Criteria:**
- **Given** I have granted HealthKit write permissions
- **When** I complete a workout
- **Then** workout is written to HealthKit as a Strength Training activity with:
  - Start/end time
  - Duration
  - Active energy burned (estimated from volume and time)
  - Total volume (as custom metadata)
- **And** workout appears in Apple Fitness app
- **And** contributes to closing activity rings

#### Story 12.2: Read Body Composition Data
**As a** user tracking body metrics in Apple Health
**I want** IronForge to read my weight and body fat
**So that** I can correlate training with body composition changes

**Acceptance Criteria:**
- **Given** I have granted HealthKit read permissions for body measurements
- **When** I navigate to Profile → Stats
- **Then** I see current weight and body fat percentage (if available)
- **And** I see a trend chart showing weight over time
- **And** strength metrics can be filtered as "Per lb bodyweight" (e.g., squat as multiple of BW)

---

### Epic 13: Apple Watch Companion

#### Story 13.1: Mirror Workout to Watch
**As an** Apple Watch user
**I want** my active workout displayed on my wrist
**So that** I don't need to handle my phone during training

**Acceptance Criteria:**
- **Given** I start a workout on iPhone with Apple Watch paired
- **When** the workout begins
- **Then** IronForge Watch app launches automatically
- **And** Watch displays: current exercise, set number, target reps, rest timer
- **And** I receive haptic feedback when rest timer completes
- **And** screens stay in sync with iPhone (if I swap exercises on phone, watch updates)

#### Story 13.2: Log Sets from Watch
**As an** Apple Watch user
**I want to** log sets directly from my wrist
**So that** I can train completely hands-free

**Acceptance Criteria:**
- **Given** I am in an active workout on Apple Watch
- **When** I complete a set
- **Then** I can input weight and reps using Digital Crown and/or on-screen pickers
- **And** I can tap "Log Set" to save
- **And** data syncs to iPhone immediately
- **And** rest timer starts automatically on Watch

#### Story 13.3: Heart Rate Monitoring
**As a** user optimizing rest periods
**I want to** see my heart rate during workouts
**So that** I can rest until HR drops to target zone

**Acceptance Criteria:**
- **Given** I wear Apple Watch during workout
- **When** workout is active
- **Then** current heart rate displays on both Watch and iPhone
- **And** I can set a "rest until HR < X bpm" option for rest timer
- **And** timer alerts me when HR drops below threshold
- **And** HR data is saved with workout for post-analysis

---

### Epic 14: Home Screen Widgets

#### Story 14.1: Today's Workout Widget
**As a** user planning my day
**I want** a home screen widget showing today's workout
**So that** I know what to expect without opening the app

**Acceptance Criteria:**
- **Given** I add an IronForge widget to my home screen
- **When** the widget loads
- **Then** it displays: workout name, muscle groups, duration, exercise count
- **And** tapping the widget opens the app to workout detail
- **And** widget updates daily at midnight with next workout
- **And** available in small, medium, and large sizes

#### Story 14.2: Progress Widget
**As a** goal-driven user
**I want** a widget showing weekly progress
**So that** I stay aware of my consistency

**Acceptance Criteria:**
- **Given** I add a Progress widget
- **When** it loads
- **Then** it shows: "3/4 workouts this week" with visual progress bar
- **And** displays current streak count
- **And** shows color-coded recovery heatmap (in medium/large sizes)
- **And** updates after each workout completion

---

### Epic 15: Live Activities

#### Story 15.1: Workout Live Activity
**As an** iOS 16+ user during a workout
**I want** live workout progress on my lock screen
**So that** I can glance at my phone without unlocking

**Acceptance Criteria:**
- **Given** I start a workout on iOS 16+ device
- **When** workout begins
- **Then** a Live Activity appears on lock screen and Dynamic Island showing:
  - Current exercise name
  - Set X of Y
  - Rest timer countdown (when resting)
  - Total workout duration
- **And** Live Activity updates in real-time as I log sets
- **And** tapping Live Activity opens app to workout
- **And** Live Activity ends when I complete or cancel workout

---

### Epic 16: Settings & Preferences

#### Story 16.1: Unit Preferences
**As a** user outside the US
**I want to** switch between lbs and kg
**So that** weights display in my preferred unit system

**Acceptance Criteria:**
- **Given** I navigate to Settings → Units
- **When** I toggle "Use Metric (kg)"
- **Then** all weight displays convert to kg throughout the app
- **And** weight inputs accept kg values
- **And** historical data converts correctly (e.g., 225 lbs → 102 kg)
- **And** preference persists across sessions

#### Story 16.2: Rest Timer Customization
**As a** user with specific rest needs
**I want to** customize default rest timer durations
**So that** timers match my training style

**Acceptance Criteria:**
- **Given** I navigate to Settings → Workout Preferences
- **When** I adjust "Default Rest Times"
- **Then** I can set separate durations for:
  - Compound exercises (e.g., 180 seconds)
  - Isolation exercises (e.g., 90 seconds)
  - Cardio/circuits (e.g., 60 seconds)
- **And** I can enable/disable auto-start rest timer
- **And** I can enable/disable audio/haptic alerts

#### Story 16.3: Notification Settings
**As a** user managing alerts
**I want to** control which notifications I receive
**So that** I'm not disturbed unnecessarily

**Acceptance Criteria:**
- **Given** I navigate to Settings → Notifications
- **When** I view notification toggles
- **Then** I can enable/disable:
  - Workout reminders (scheduled times)
  - Rest day notifications
  - Milestone achievements
  - Weekly summary emails
  - Promotional messages
- **And** changes save immediately

---

### Epic 17: Subscription Management

#### Story 17.1: Freemium Restrictions
**As a** free tier user
**I want to** understand limitations
**So that** I know what premium unlocks

**Acceptance Criteria:**
- **Given** I am on the free tier
- **When** I attempt to generate a 2nd workout in a week
- **Then** I see a paywall: "Unlock unlimited workouts with Premium"
- **And** free tier limits include:
  - 1 workout per week (can complete repeatedly)
  - Exercise library limited to 100 basic movements
  - No Apple Watch companion
  - No widgets
  - No email reports
- **And** I see a "Compare Plans" button

#### Story 17.2: Subscribe to Premium
**As a** user ready to upgrade
**I want to** subscribe easily
**So that** I unlock all features

**Acceptance Criteria:**
- **Given** I tap "Go Premium" anywhere in app
- **When** the paywall loads
- **Then** I see pricing options:
  - Monthly: $12.99/month
  - Annual: $99.99/year (save 23%, $8.33/month)
- **And** I see feature comparison table (Free vs Premium)
- **And** I see "7-day free trial" offer (new subscribers)
- **And** I can tap a plan to purchase via StoreKit
- **And** after successful purchase, all premium features unlock immediately

#### Story 17.3: Restore Purchases
**As a** user reinstalling the app
**I want to** restore my subscription
**So that** I don't lose access

**Acceptance Criteria:**
- **Given** I previously subscribed on this Apple ID
- **When** I reinstall IronForge and tap "Restore Purchases"
- **Then** app verifies subscription status with StoreKit
- **And** premium features unlock if subscription is active
- **And** I see confirmation: "Premium subscription restored"

---

### Epic 18: Backend Services

#### Story 18.1: Cloud Sync
**As a** multi-device user
**I want** my data synced across iPhone and iPad
**So that** I can access workouts anywhere

**Acceptance Criteria:**
- **Given** I sign in with an IronForge account
- **When** I log a workout on iPhone
- **Then** workout appears on iPad within 5 seconds
- **And** synced data includes: workout logs, saved workouts, settings, training plan, PRs
- **And** sync works bi-directionally
- **And** conflicts are resolved (last-write-wins)

#### Story 18.2: Weekly Email Report
**As a** premium subscriber
**I want** a weekly email summary
**So that** I can review progress in my inbox

**Acceptance Criteria:**
- **Given** I am a premium subscriber with email notifications enabled
- **When** each Sunday at 6 PM (my timezone)
- **Then** I receive an email titled "Your IronForge Weekly Report - [Date Range]"
- **And** email includes:
  - Workouts completed
  - Total volume moved
  - PRs achieved
  - Current streak
  - Muscle group distribution chart
  - Top 3 exercises by volume
- **And** email has responsive HTML design
- **And** includes link to view full report in app

#### Story 18.3: Share Workout Link
**As a** user proud of a workout
**I want to** generate a shareable link
**So that** I can show friends or post to social media

**Acceptance Criteria:**
- **Given** I complete a workout
- **When** I tap "Share Workout"
- **Then** app generates a unique URL (e.g., ironforge.app/w/abc123)
- **And** I can copy link or share via system share sheet
- **And** when someone opens the link, they see:
  - Workout name and date
  - Exercises with sets × reps × weight
  - Total volume and duration
  - My first name (privacy: no last name)
- **And** viewer can tap "Try This Workout" to save to their library (requires IronForge account)

---

### Epic 19: Plate Calculator

#### Story 19.1: Barbell Loading Calculator
**As a** user loading a barbell
**I want** to see which plates to add
**So that** I reach my target weight efficiently

**Acceptance Criteria:**
- **Given** I am logging a barbell exercise (e.g., Squat)
- **When** I enter a target weight (e.g., 225 lbs)
- **Then** I see "Plate Calculator" button
- **And** tapping it shows: "Load each side with: 1 × 45 lb, 1 × 25 lb, 1 × 5 lb"
- **And** calculation accounts for: 45 lb bar (configurable to 35 lb or 55 lb)
- **And** uses standard plates available in gym (45, 35, 25, 10, 5, 2.5 lbs)
- **And** optimizes for fewest plates
- **And** supports kg mode (20 kg bar, 25, 20, 15, 10, 5, 2.5, 1.25 kg plates)

---

### Epic 20: Exercise Notes & Media

#### Story 20.1: Add Set Notes
**As a** user tracking subjective feel
**I want to** add notes to individual sets
**So that** I remember context for future review

**Acceptance Criteria:**
- **Given** I log a set during a workout
- **When** I tap "Add Note" on the set
- **Then** I can type or use dictation to add text (e.g., "Felt easy, could've done 2 more")
- **And** note saves with the set
- **And** I can view notes when reviewing exercise history
- **And** notes are searchable

#### Story 20.2: Log Pain or Discomfort
**As a** user experiencing joint pain
**I want to** flag exercises that cause issues
**So that** the app can adjust future programming

**Acceptance Criteria:**
- **Given** I am on an exercise during a workout
- **When** I tap "Report Issue"
- **Then** I can select: Joint Pain, Muscle Strain, Poor Form, Equipment Issue
- **And** I can specify location (e.g., "Left Shoulder")
- **And** app suggests alternative exercises immediately
- **And** future workouts deprioritize or exclude that exercise until I clear the flag

---

### Epic 21: Warm-up & Cool-down

#### Story 21.1: Auto-Generated Warm-up Sets
**As a** user starting heavy compound lifts
**I want** progressive warm-up sets calculated automatically
**So that** I prepare safely for working weights

**Acceptance Criteria:**
- **Given** I start a compound lift (Squat, Bench, Deadlift) with working weight 225 lbs
- **When** I view the exercise
- **Then** I see suggested warm-up protocol:
  - Set 1: 45 lbs (bar) × 10
  - Set 2: 95 lbs × 5
  - Set 3: 135 lbs × 5
  - Set 4: 185 lbs × 3
  - Set 5: 205 lbs × 2
  - Working Sets: 225 lbs × 5 × 3
- **And** warm-up sets are logged separately (don't count toward volume)
- **And** I can skip warm-ups if already warmed up

#### Story 21.2: Cool-down Stretches
**As a** user finishing a workout
**I want** suggested cool-down stretches
**So that** I aid recovery

**Acceptance Criteria:**
- **Given** I complete a leg workout
- **When** I tap "Finish Workout"
- **Then** I see optional "Cool-down Routine - 5 min" module
- **And** includes 4-5 stretches targeting worked muscle groups (e.g., quad stretch, hamstring stretch)
- **And** each stretch has a timer (30-60 seconds)
- **And** completing cool-down adds 5 min to total workout time
- **And** I can skip if short on time

---

### Epic 22: Exercise Form Videos

#### Story 22.1: Watch Form Video
**As a** user learning an exercise
**I want to** watch a demonstration video
**So that** I perform the movement safely

**Acceptance Criteria:**
- **Given** I am viewing an exercise detail or about to perform it in a workout
- **When** I tap the video thumbnail
- **Then** video plays inline (15-30 second loop)
- **And** video shows:
  - Side angle (primary)
  - Front angle (secondary, can toggle)
  - Key position freeze-frames with text cues
- **And** video is optimized for low bandwidth (offline-capable after first load)
- **And** I can pause, replay, or skip

---

### Epic 23: Workout Sharing & Social (V2)

#### Story 23.1: Follow Other Users
**As a** user inspired by others
**I want to** follow other IronForge users
**So that** I can see their workouts and progress

**Acceptance Criteria:**
- **Given** another user shares their IronForge profile link
- **When** I open the link and tap "Follow"
- **Then** their public workouts appear in my "Following" feed
- **And** I see: workout name, date, exercises, volume (no detailed weights unless they opt-in)
- **And** I can tap "Try This Workout" to copy to my library
- **And** I can unfollow at any time

#### Story 23.2: Community Workout Library
**As a** user seeking inspiration
**I want to** browse popular workouts shared by the community
**So that** I can discover new routines

**Acceptance Criteria:**
- **Given** I navigate to Discover → Community Workouts
- **When** the screen loads
- **Then** I see trending workouts ranked by: saves, completions, ratings
- **And** I can filter by: goal (strength, hypertrophy), equipment, duration, muscle group
- **And** I can preview workout and save to my library
- **And** I see author attribution (username) and like/save counts

---

### Epic 24: AI Coaching Suggestions (V2)

#### Story 24.1: Deload Recommendation
**As a** user accumulating fatigue
**I want** AI to suggest when to deload
**So that** I avoid overtraining

**Acceptance Criteria:**
- **Given** I have trained 4+ weeks without a deload
- **And** my performance metrics show declining RiR (sets closer to failure) or reduced volume capacity
- **When** I open the app
- **Then** I see a coaching card: "Consider a deload week - Your performance indicates accumulated fatigue"
- **And** I can tap "Plan Deload" to schedule a reduced-volume week
- **And** I can dismiss if I disagree

#### Story 24.2: Exercise Substitution Suggestions
**As a** user plateaued on an exercise
**I want** AI to suggest alternative movements
**So that** I break through sticking points

**Acceptance Criteria:**
- **Given** my Bench Press has stalled for 3+ weeks (same weight × reps)
- **When** I view Bench Press in workout or history
- **Then** I see a suggestion: "Plateau detected - Try these variations: Close-Grip Bench, Pause Bench, Dumbbell Press"
- **And** I can tap a variation to swap it into next workout
- **And** I can dismiss suggestion

---

### Epic 25: Accessibility Features

#### Story 25.1: VoiceOver Support
**As a** visually impaired user
**I want** full VoiceOver support
**So that** I can navigate and log workouts

**Acceptance Criteria:**
- **Given** I enable VoiceOver on iOS
- **When** I open IronForge
- **Then** all UI elements have descriptive labels (e.g., "Squat, 3 sets of 5 reps at 225 pounds")
- **And** I can navigate workout logging via swipe gestures
- **And** rest timer announces time remaining
- **And** workout completion announces summary stats

#### Story 25.2: Dynamic Type Support
**As a** user with low vision
**I want** text to scale with system settings
**So that** content is readable

**Acceptance Criteria:**
- **Given** I increase system text size to "Extra Large"
- **When** I open IronForge
- **Then** all text scales proportionally
- **And** layout reflows to accommodate larger text without clipping
- **And** buttons remain tappable and distinct

#### Story 25.3: High Contrast Mode
**As a** user with visual impairments
**I want** a high contrast theme
**So that** UI elements are distinguishable

**Acceptance Criteria:**
- **Given** I enable "Increase Contrast" in iOS accessibility settings
- **When** IronForge is opened
- **Then** app uses high contrast variants of colors (darker darks, brighter accents)
- **And** borders appear on buttons and cards for clear separation
- **And** WCAG AAA contrast ratios are met (7:1 for normal text, 4.5:1 for large text)

---

## 6. Non-Functional Requirements

### 6.1 Offline-First Architecture

**Requirement:** All core workout features must function without internet connectivity.

**Rationale:** Many users train in gym dead zones, basements, or travel locations with poor connectivity. Workout logging cannot depend on network availability.

**Implementation:**
- Local SQLite database stores all workouts, exercises, user settings
- Workout generation algorithm runs entirely client-side
- Exercise library and form videos cached after first load
- Cloud sync operates as background reconciliation when connectivity returns
- Network requests fail gracefully with clear user messaging

**Success Criteria:**
- User can generate workouts, log sets, view history with airplane mode enabled
- App launches and displays last known state in <2s offline
- Sync conflict resolution handles concurrent edits on multiple devices

---

### 6.2 Privacy & Data Protection

**Requirement:** User data must be protected with transparency and minimal tracking.

**Rationale:** Fitness data is sensitive. Users should trust IronForge with their workout logs, body metrics, and training patterns. Comply with Apple's privacy guidelines and App Store requirements.

**Implementation:**
- **No Third-Party Analytics by Default:** No tracking SDKs (Firebase, Mixpanel, etc.) without explicit opt-in
- **Privacy-First Analytics:** If user consents, log events without PII (see Analytics Events section)
- **Apple Privacy Nutrition Labels:** Accurate declaration of data collection and usage
- **HealthKit Data Handling:** All HealthKit data stays on-device unless user explicitly enables cloud backup
- **Account Deletion:** Users can delete account and all data via in-app flow
- **Data Portability:** Users can export all workout logs as JSON or CSV

**Success Criteria:**
- App Store privacy label shows: "Data Not Collected" for non-subscribers, minimal collection for premium
- Zero PII in analytics events (no emails, names, ages in logs)
- GDPR/CCPA compliant data deletion within 30 days of request

---

### 6.3 Accessibility (WCAG 2.1 Level AA)

**Requirement:** App must be usable by people with disabilities.

**Rationale:** Strength training should be accessible to all users regardless of physical or sensory abilities.

**Implementation:**
- **VoiceOver Compatibility:**
  - All buttons, inputs, and interactive elements have semantic labels
  - Workout flow navigable via swipe gestures
  - Set logging supports VoiceOver dictation
- **Dynamic Type:**
  - All text scales from "Extra Small" to "AX5" system sizes
  - Layout uses flexible containers that reflow
- **Color Contrast:**
  - All text meets WCAG AA contrast ratios (4.5:1 for normal, 3:1 for large)
  - High Contrast mode boosts to AAA (7:1 / 4.5:1)
- **Reduced Motion:**
  - App respects system Reduce Motion setting
  - Animations disabled or simplified (e.g., crossfades instead of zooms)
- **Switch Control:**
  - App navigable via external switch devices
  - Workout logging supports single-switch scanning
- **Voice Control (Future):**
  - V2 feature: "Start workout", "Log set 225 by 8", "Next exercise"

**Success Criteria:**
- VoiceOver user can complete full workout flow without sighted assistance
- App passes Accessibility Inspector automated tests
- Color blindness simulator shows clear distinction of recovery heatmap states

---

### 6.4 Performance Benchmarks

**Requirement:** App must feel fast and responsive on all supported devices.

**Device Support:** iPhone 12 and newer (iOS 16+), Apple Watch Series 6+ (watchOS 9+)

**Benchmarks:**
- **App Launch:** Cold start <2.0s, warm start <1.0s
- **Workout Generation:** <500ms from tap to displayed workout
- **Set Logging:** <200ms from tap "Log Set" to UI confirmation
- **Scrolling:** 60 fps (or 120 fps on ProMotion devices) in all lists
- **Exercise Library Search:** <100ms to display results as user types
- **Database Queries:** <50ms for typical queries (retrieve single workout, exercise history)
- **Cloud Sync:** Background sync completes within 10s of connectivity restoration

**Implementation:**
- Swift with SwiftUI for native performance
- Background queue for workout generation algorithm
- Lazy loading for exercise library and history lists
- Image caching with aggressive compression for form videos
- Database indexes on frequently queried fields (date, exercise_id, user_id)

**Success Criteria:**
- 95th percentile launch time <2.0s measured via Xcode Instruments
- Zero dropped frames during workout logging (profiled with Core Animation FPS tool)
- App feels "instant" on iPhone 14 Pro and newer

---

### 6.5 Reliability & Error Handling

**Requirement:** App must handle errors gracefully without losing user data.

**Implementation:**
- **Crash Recovery:** If app crashes during workout, unsaved sets are auto-recovered on next launch
- **Network Failures:** Sync retries with exponential backoff (5s, 15s, 30s, 60s intervals)
- **Database Corruption:** Automatic backup every 24 hours, restore flow if corruption detected
- **Invalid States:** Defensive coding prevents nil crashes (force unwraps only where guaranteed safe)

**Success Criteria:**
- Crash rate <0.1% (industry standard: <1%)
- User-reported data loss incidents: 0 per 100K users
- All errors logged to backend for monitoring

---

### 6.6 Scalability

**Requirement:** App must support users with extensive training history.

**Rationale:** Advanced users may log 500+ workouts per year over multiple years. Database and UI must handle 1000s of logged workouts.

**Implementation:**
- Pagination for workout history (load 50 workouts at a time)
- Exercise history aggregates data (don't load all 1000 logs, summarize by week/month)
- Archive old workouts (>1 year) to compressed format, load on-demand

**Success Criteria:**
- App performs identically for user with 10 workouts vs 10,000 workouts
- Query time remains <100ms regardless of history size

---

### 6.7 Battery Efficiency

**Requirement:** Active workout mode must not excessively drain battery.

**Implementation:**
- Reduce screen refresh rate to 60 Hz during workout (if device supports ProMotion)
- Minimize background processing (workout logic only when user interacts)
- Apple Watch app uses efficient heart rate sampling (once per 5 seconds, not continuous)

**Success Criteria:**
- 1-hour workout consumes <15% battery on iPhone 14 (screen on)
- Apple Watch workout mode consumes <10% battery per hour

---

## 7. Analytics Events

**Privacy Principle:** Log user behavior patterns without personally identifiable information (PII).

**Events to Track (if user opts-in):**

### Onboarding & Account
- `onboarding_started` (no params)
- `onboarding_completed` (params: `goal`, `experience_level`, `training_frequency`, `equipment_type`)
- `account_created` (params: `signup_method` = "email" | "apple")
- `subscription_started` (params: `plan` = "monthly" | "annual", `trial` = bool)
- `subscription_cancelled` (params: `reason` = "too_expensive" | "not_using" | "other", `days_active`)

### Workout Generation & Execution
- `workout_generated` (params: `workout_type`, `duration_min`, `exercise_count`, `equipment`)
- `workout_started` (params: `workout_type`, `time_of_day` = "morning" | "afternoon" | "evening")
- `workout_completed` (params: `workout_type`, `duration_min`, `exercises_completed`, `total_volume_lbs`, `difficulty_rating`)
- `workout_abandoned` (params: `workout_type`, `exercises_completed`, `minutes_elapsed`)
- `exercise_swapped` (params: `original_exercise_category`, `reason` = "pain" | "preference" | "equipment")
- `workout_modified` (params: `modification_type` = "duration" | "muscle_swap" | "saved_workout")

### Logging & Interaction
- `set_logged` (params: `exercise_type` = "compound" | "isolation", `rir_value`, `time_since_previous_set_sec`)
- `rest_timer_used` (params: `duration_sec`, `timer_action` = "completed" | "skipped" | "extended")
- `pr_achieved` (params: `exercise_category`, `pr_type` = "1rm" | "volume" | "reps")
- `plate_calculator_opened` (params: `exercise_category`)

### Features & Navigation
- `screen_viewed` (params: `screen_name` = "home" | "log" | "recovery" | "library" | "settings")
- `exercise_library_searched` (params: `filter_type` = "muscle" | "equipment" | "name")
- `exercise_video_watched` (params: `exercise_category`, `watch_duration_sec`)
- `saved_workout_created` (params: `exercise_count`, `source` = "scratch" | "template" | "generated")
- `recovery_heatmap_viewed` (no params)
- `widget_interacted` (params: `widget_type` = "today" | "progress" | "recovery")
- `apple_watch_workout` (params: `interaction_type` = "set_logged" | "timer_used" | "hr_monitored`)

### Engagement & Retention
- `app_opened` (params: `session_number`, `days_since_last_open`)
- `streak_milestone` (params: `days_count`)
- `achievement_unlocked` (params: `achievement_type`, `achievement_value`)
- `weekly_report_viewed` (params: `view_source` = "app" | "email")
- `workout_shared` (params: `share_destination` = "link" | "social" | "message`)

### Errors & Issues
- `error_occurred` (params: `error_type` = "sync_failed" | "generation_failed" | "crash_recovered", `error_code`)
- `pain_reported` (params: `body_region`, `severity` = "mild" | "moderate" | "severe")

**Implementation Notes:**
- All events timestamped with UTC time (no timezone, which could reveal location)
- No user IDs logged (use random session IDs that reset monthly)
- Exercise names aggregated into categories (e.g., "Squat Variation" not "Barbell Back Squat")
- Weights/reps not logged (only aggregates like volume or PR boolean)

---

## 8. Risks & Mitigations

### Risk 1: Algorithm Generates Ineffective or Dangerous Workouts
**Likelihood:** Medium
**Impact:** High (user injury, poor results, churn)

**Mitigation:**
- Implement conservative volume/intensity guidelines based on exercise science literature
- Beta test with 100+ users (beginners to advanced) for 8 weeks before public launch
- Include safety checks: max sets per muscle group per session, minimum rest days
- Add user feedback loop: "Was this workout appropriate?" after every session
- Liability: Include disclaimer that app is not medical advice, consult physician before starting

---

### Risk 2: Users Injure Themselves Due to Poor Form
**Likelihood:** Medium
**Impact:** High (legal liability, negative reviews)

**Mitigation:**
- Invest in high-quality form videos with certified trainers
- Include written cues emphasizing safety (e.g., "Keep core braced", "Control the descent")
- Add "New to this exercise?" tooltips with beginner modifications
- Disclaimer: App provides guidance, not personal training
- Insurance: Obtain product liability insurance

---

### Risk 3: Data Loss or Corruption
**Likelihood:** Low
**Impact:** High (user trust destroyed)

**Mitigation:**
- Automated daily backups to iCloud (if user opts-in)
- Local database backups every 24 hours (stored on-device)
- Crash recovery: auto-save workout state every 30 seconds during active workout
- Sync conflict resolution: last-write-wins with user notification if conflict detected
- Testing: Extensive QA on database migrations and edge cases

---

### Risk 4: Poor Free-to-Paid Conversion
**Likelihood:** Medium
**Impact:** High (business unsustainable)

**Mitigation:**
- 7-day free trial for all premium features to demonstrate value
- In-app messaging highlighting premium benefits at key moments (e.g., after 3 workouts: "Unlock unlimited")
- Optimize paywall with A/B testing (pricing, copy, visuals)
- Collect feedback: exit survey when users cancel trial ("What would make you subscribe?")
- Benchmark: Target 15% conversion, adjust pricing/features if below 10% after 3 months

---

### Risk 5: Copycat Apps or IP Infringement Claims
**Likelihood:** Medium (fitness app market is crowded)
**Impact:** Medium (competitive pressure, potential legal issues)

**Mitigation:**
- Ensure all assets are original (no Fitbod branding, screenshots, or proprietary algorithms)
- Brand differentiation: unique name (IronForge), visual identity (dark theme, orange/teal), voice
- Patent-free approach: use established exercise science principles, not proprietary formulas
- Trademark registration: Register "IronForge" and logo
- Defensive: Monitor App Store for clones, issue takedown notices if necessary

---

### Risk 6: Apple Watch App Drains Battery Excessively
**Likelihood:** Medium
**Impact:** Medium (negative reviews, user frustration)

**Mitigation:**
- Optimize watchOS app for low power consumption (reduce screen updates, efficient HR sampling)
- Beta test battery life extensively (target: <10% per hour)
- Provide user control: "Disable Always-On Display During Workouts" setting
- Communicate expectations: tooltip explaining battery usage when first pairing Watch

---

### Risk 7: HealthKit Integration Rejected by Apple
**Likelihood:** Low (if following guidelines)
**Impact:** Medium (delayed launch, must revise features)

**Mitigation:**
- Study Apple HealthKit guidelines thoroughly
- Justify all data requests (read: body metrics for relative strength; write: completed workouts)
- Avoid excessive permissions (don't request sleep data if not used)
- Transparent privacy labels: clearly explain why each permission is needed
- Pre-submission review: consult Apple's App Review guidelines, submit early for feedback

---

### Risk 8: Backend Costs Exceed Revenue
**Likelihood:** Low (with proper architecture)
**Impact:** High (unsustainable operations)

**Mitigation:**
- Minimize backend dependency: most features work offline
- Use cost-effective infrastructure: AWS Lambda for serverless compute, S3 for storage, CloudFront CDN for videos
- Premium-only backend features: email reports, share links (no free tier backend load)
- Monitor costs: set CloudWatch alarms if spending exceeds $500/month initially
- Pricing: Ensure ARPU ($12.99/month) covers infrastructure costs with 70%+ margin

---

### Risk 9: Negative App Store Reviews Due to Bugs
**Likelihood:** Medium (all apps have bugs)
**Impact:** High (low rating hurts discoverability)

**Mitigation:**
- Extensive QA: manual testing on 5+ device models (iPhone 12, 13, 14, 15, SE)
- Beta testing: TestFlight with 500+ users for 4 weeks before launch
- Crash reporting: Integrate Sentry or similar (privacy-compliant) for crash logs
- Rapid response: Fix critical bugs within 48 hours, minor bugs within 1 week
- Engage users: respond to every negative review, offer support, push fixes
- Target: Maintain 4.5+ star rating (industry standard for premium apps)

---

### Risk 10: User Retention Drops After Initial Excitement
**Likelihood:** High (common in fitness apps)
**Impact:** High (churn kills subscription business)

**Mitigation:**
- Onboarding excellence: first workout must be smooth and confidence-building
- Streak mechanics: gamify consistency with visual streaks and milestone badges
- Weekly reports: keep users engaged with email summaries showing progress
- Push notifications: gentle reminders ("You haven't worked out in 3 days, ready to forge your strength?")
- Content updates: add new exercises, programs, challenges quarterly
- Community (V2): social features drive long-term engagement
- Measure: Track 30-day, 90-day retention. Target 60% at 30 days, 40% at 90 days.

---

## 9. Scope Definition

### 9.1 MVP (Minimum Viable Product) - Launch Target

**Goal:** Deliver core workout generation, logging, and recovery features to prove value proposition.

**In Scope:**
- User onboarding with questionnaire (7 questions)
- Smart workout generation based on training plan, equipment, recovery
- Workout execution UI: set logging, rest timers, RiR tracking
- Exercise library: 200 essential exercises with form videos
- Muscle recovery heatmap (visual body avatar)
- Training plan selection: 5 pre-built plans (Full Body, Upper/Lower, PPL, Powerlifting, Bodybuilding)
- Daily workout mods: adjust duration, swap muscles, pick saved workout
- Saved workouts library (save up to 10 workouts)
- Workout log: calendar view, basic exercise history
- Basic progress tracking: PR detection, weekly volume totals
- Settings: units (lbs/kg), rest timer preferences, notification toggles
- Freemium model: 1 workout/week free, unlimited premium
- StoreKit 2 subscription (monthly/annual)
- Offline-first: all features work without internet

**Out of Scope (Defer to V1 or V2):**
- Apple Watch companion
- Widgets
- Live Activities
- HealthKit integration
- Email reports
- Workout sharing
- Advanced analytics (trend charts)
- Streaks and milestones (beyond basic tracking)
- Plate calculator
- On-demand templates library (limited to 5 in MVP)

**Success Criteria:**
- 1,000 downloads in first month
- 20% of users complete onboarding
- 50% of users who start a workout complete it
- 4.0+ App Store rating
- 10% free-to-paid conversion

**Timeline:** 4 months (design: 4 weeks, development: 12 weeks, QA/beta: 2 weeks, launch prep: 1 week)

---

### 9.2 V1 (Version 1.0) - 3 Months Post-MVP

**Goal:** Enhance engagement, retention, and platform integration.

**Added Features:**
- **Full Recovery System:** Enhanced heatmap with estimated recovery times, fatigue accumulation tracking
- **Streaks & Milestones:** Visual streak counter on home screen, 20 achievement badges (volume, consistency, strength milestones)
- **Weekly Progress Reports:** In-app summary cards showing weekly volume, PRs, muscle distribution
- **Apple Watch Basic:** Mirror workout to watch, log sets from wrist, rest timer haptics (no standalone workouts)
- **Home Screen Widgets:** Small/medium/large widgets showing today's workout, weekly progress, recovery heatmap
- **Enhanced Exercise Library:** Expand to 400 exercises, add filters (difficulty, muscle, equipment)
- **Saved Workouts Expansion:** Unlimited saved workouts (premium), 10 on-demand templates
- **Plate Calculator:** Barbell loading helper
- **Exercise Notes:** Add text notes to sets, flag pain/discomfort
- **Warm-up Sets:** Auto-generated warm-up protocols for compound lifts

**Backend (Premium Only):**
- Cloud sync across devices
- Weekly email reports (sent Sunday evenings)

**Success Metrics:**
- 30-day retention improves from 50% to 60%
- 15% free-to-paid conversion
- 25% of premium users engage with Apple Watch
- 4.5+ App Store rating

**Timeline:** 3 months (development: 10 weeks, QA: 2 weeks)

---

### 9.3 V2 (Version 2.0) - 6-12 Months Post-V1

**Goal:** Differentiate with AI coaching, social features, and advanced analytics.

**Added Features:**
- **AI Coaching Suggestions:**
  - Deload recommendations based on fatigue accumulation
  - Exercise substitutions for plateau breaking
  - Volume/intensity adjustments for auto-regulation
- **Social Features:**
  - Shareable workout links (public URLs)
  - Follow other users, view their public workouts
  - Community workout library (browse/save popular routines)
  - Leaderboards (optional, privacy-controlled)
- **Advanced Analytics:**
  - Detailed strength trend charts (1RM estimates, volume over time)
  - Body composition tracking (integrate with HealthKit weight/BF%)
  - Training load analysis (TSS-like metric)
  - Export data as CSV/JSON
- **Apple Watch Standalone:**
  - Workouts can be generated and logged entirely on Watch (no iPhone required)
  - Offline syncing when iPhone reconnects
- **Live Activities:**
  - Real-time workout progress on lock screen and Dynamic Island
- **Accessibility Enhancements:**
  - Voice logging (Siri integration: "Log set 225 by 8")
  - Enhanced VoiceOver with audio cues for rest timers
- **Monthly Email Reports:**
  - Deeper insights: volume by muscle group, exercise frequency heatmap, progress photos comparison (if user uploads)
- **Customization:**
  - Theme options (dark with orange, dark with blue, light mode)
  - Custom rest timer sounds

**Backend:**
- Machine learning model for workout recommendations (cloud-based)
- Social graph infrastructure (user follows, feed generation)
- Share link service with analytics

**Success Metrics:**
- 90-day retention improves to 50%
- 20% of users engage with social features
- <3% monthly churn rate
- 50K monthly active users
- 4.7+ App Store rating

**Timeline:** 6-12 months (phased rollout: AI coaching first, then social, then advanced analytics)

---

## 10. IP Constraints & Legal Compliance

### 10.1 Intellectual Property Constraints

**Requirement:** IronForge must be 100% original intellectual property, with no infringement on existing fitness apps (specifically Fitbod or others).

**Constraints:**

1. **No Fitbod Assets or Branding:**
   - Do not use any Fitbod logos, color schemes, typography, screenshots, or marketing copy
   - IronForge brand is distinct: name, tagline, visual identity (dark theme, orange #FF6B35, teal #2EC4B6)
   - All UI designs must be original (no copying of screen layouts, iconography, or interaction patterns verbatim)

2. **No Proprietary Algorithms:**
   - Do not reverse-engineer or replicate Fitbod's specific workout generation algorithm
   - IronForge's algorithm must be based on publicly available exercise science principles (progressive overload, periodization, recovery management)
   - Acceptable references: academic research (e.g., NSCA guidelines, Schoenfeld hypertrophy studies), open-source fitness libraries

3. **Original Exercise Library:**
   - Exercise names, descriptions, and instructions must be written in original language
   - Form videos must be filmed with hired trainers or licensed from stock footage providers (no ripping from YouTube or competitor apps)
   - Exercise categorization (muscle groups, equipment) is factual and non-copyrightable, but presentation must be unique

4. **No Trade Secret Misappropriation:**
   - Development team must not include former Fitbod employees who signed non-compete or confidentiality agreements (or ensure sufficient time has passed per local laws)
   - Do not use any internal Fitbod documents, codebases, or proprietary data

5. **Inspired By, Not Copied:**
   - It is legal to create a Fitbod-style app (functionality and concepts are not copyrightable)
   - However, specific expression (code, designs, copy) must be original
   - Differentiation: IronForge offers unique features (muscle recovery heatmap visualization, RiR-focused tracking, dark theme optimized for gym environments)

---

### 10.2 Legal Compliance

**Medical Disclaimer:**
- App must include prominent disclaimer: "IronForge is not a medical device. Consult a physician before starting any exercise program. Use at your own risk."
- Onboarding flow includes health screening question: "Do you have any medical conditions? If yes, consult your doctor before using this app."

**App Store Guidelines:**
- Comply with Apple App Store Review Guidelines (sections on Health & Fitness, Subscriptions, Privacy)
- Accurate Privacy Nutrition Labels
- Clear subscription terms (auto-renewal, cancellation policy)
- Provide "Restore Purchases" functionality

**Data Protection Regulations:**
- GDPR (Europe): Right to access, delete, export data
- CCPA (California): Do Not Sell My Personal Information link in settings (if applicable)
- Data processing agreements with backend providers (AWS)

**Accessibility:**
- Section 508 compliance (US federal accessibility standards, if targeting government/enterprise)
- WCAG 2.1 Level AA for web-based components (email reports)

**Payment Processing:**
- PCI DSS compliance: Use Apple's StoreKit (Apple handles payment processing, IronForge never sees credit card data)

**Liability Insurance:**
- Obtain product liability insurance covering user injuries (consult insurance broker for fitness app coverage)

---

### 10.3 Open Source Dependencies

**Permitted:**
- Use open-source libraries with permissive licenses (MIT, Apache 2.0, BSD)
- Examples: Alamofire (networking), Kingfisher (image caching), Charts (analytics visualizations)
- Must attribute licenses in app (Settings → About → Open Source Licenses)

**Prohibited:**
- GPL or AGPL licensed code (requires open-sourcing entire app)

---

### 10.4 Trademark Registration

**Action Items:**
- Register "IronForge" trademark in relevant categories:
  - Class 9: Downloadable mobile applications for fitness
  - Class 41: Providing online fitness instruction and training services
- Register logo and tagline ("Forge Your Strength") if budget allows
- Monitor App Store for copycats, issue takedown notices if clones appear

---

## 11. Technical Architecture (High-Level)

### 11.1 iOS App (Swift, SwiftUI)

**Layers:**
- **Presentation:** SwiftUI views, view models (MVVM pattern)
- **Business Logic:** Workout generation engine, recovery calculator, progress analytics
- **Data Layer:** Core Data (or SwiftData) for local persistence, network layer for backend API
- **Integrations:** HealthKit, StoreKit 2, WidgetKit, ActivityKit, WatchConnectivity

**Key Components:**
- `WorkoutGenerator`: Algorithm that creates workouts based on inputs (plan, recovery, equipment, history)
- `RecoveryEngine`: Tracks muscle fatigue based on volume load and time elapsed
- `ProgressTracker`: Calculates PRs, estimated 1RMs, trends
- `SyncManager`: Handles cloud sync with conflict resolution

---

### 11.2 Backend (AWS)

**Services:**
- **API Gateway + Lambda:** RESTful API for user accounts, workout sharing, email reports
- **RDS (PostgreSQL):** User accounts, subscription status, shared workout links
- **S3 + CloudFront:** Form video hosting (CDN for fast, global delivery)
- **SES (Simple Email Service):** Weekly/monthly email reports
- **Cognito (Optional):** User authentication (or use Sign in with Apple)

**API Endpoints (examples):**
- `POST /api/v1/auth/register` - Create account
- `POST /api/v1/sync` - Upload workout logs
- `GET /api/v1/sync?since={timestamp}` - Download recent changes
- `POST /api/v1/share/workout` - Generate shareable workout link
- `GET /api/v1/share/{id}` - Retrieve shared workout

---

### 11.3 Apple Watch (watchOS, SwiftUI)

**Architecture:**
- Lightweight companion app
- Receives workout data via `WatchConnectivity` from iPhone
- Local logging capability with background sync
- HealthKit integration for heart rate monitoring

---

### 11.4 Data Models (Simplified)

**User:**
- `id`, `email`, `name`, `created_at`, `subscription_tier`, `settings` (JSON)

**Workout:**
- `id`, `user_id`, `date`, `name`, `duration_sec`, `total_volume_lbs`, `difficulty_rating`, `notes`

**Exercise:**
- `id`, `name`, `description`, `video_url`, `primary_muscles` (array), `equipment` (array), `difficulty`

**WorkoutExercise (Join Table):**
- `id`, `workout_id`, `exercise_id`, `order`

**Set:**
- `id`, `workout_exercise_id`, `set_number`, `weight_lbs`, `reps`, `rir`, `notes`

**MuscleRecovery:**
- `id`, `user_id`, `muscle_group`, `last_trained_date`, `volume_accumulated`, `fatigue_score`

**TrainingPlan:**
- `id`, `user_id`, `plan_type`, `frequency`, `goal`, `start_date`, `config` (JSON)

---

## 12. Competitive Analysis

### 12.1 Direct Competitors

**Fitbod (Primary Inspiration):**
- Strengths: Excellent workout generation, recovery tracking, large exercise library
- Weaknesses: Subscription fatigue, some users find algorithm opaque
- Differentiation: IronForge offers more transparent "Why this workout?" explanations, darker UI optimized for gym lighting, RiR-focused tracking for intermediate/advanced users

**Strong (Popular Tracker):**
- Strengths: Clean UI, excellent logging UX, popular with powerlifters
- Weaknesses: No automatic workout generation (manual programming only)
- Differentiation: IronForge generates workouts automatically, reducing decision fatigue

**JEFIT:**
- Strengths: Massive exercise library, social features, free tier
- Weaknesses: Outdated UI, cluttered with ads, complicated onboarding
- Differentiation: IronForge has modern SwiftUI design, clean ad-free experience, streamlined onboarding

**Hevy:**
- Strengths: Beautiful UI, social sharing, free with generous features
- Weaknesses: No intelligent workout generation (manual only)
- Differentiation: IronForge's smart generation and recovery heatmap

---

### 12.2 Positioning

**IronForge Positioning Statement:**

"For intermediate and advanced strength trainers who want personalized, adaptive programming without hiring a coach, IronForge is an intelligent workout app that generates optimized training sessions based on your recovery state, history, and goals. Unlike manual trackers that require you to plan everything, IronForge automates the science so you can focus on the iron."

**Target Persona:** Jordan (Intermediate Lifter) and Sam (Advanced Athlete) are primary. Alex (Beginner) is secondary but important for market size.

---

## 13. Go-to-Market Strategy (Brief)

### 13.1 Launch Channels

1. **App Store Optimization (ASO):**
   - Keywords: "strength training app", "workout tracker", "gym log", "powerlifting app"
   - Screenshots highlighting dark UI, recovery heatmap, workout generation
   - 5-star review campaign (ask satisfied beta testers)

2. **Social Media:**
   - Instagram: Fitness influencer partnerships (10-50K followers in lifting/powerlifting niche)
   - Reddit: r/Fitness, r/weightroom launch posts (transparent, no spam)
   - YouTube: Sponsored segments with fitness YouTubers (e.g., Jeff Nippard, Renaissance Periodization)

3. **Content Marketing:**
   - Blog: "How to Program Strength Training", "Understanding RiR", "Recovery Science"
   - SEO for long-tail keywords ("best powerlifting app for iPhone", "Fitbod alternative")

4. **Beta Testing:**
   - TestFlight with 500 users, incentivize feedback with free annual subscriptions
   - Build community Discord/Slack for early adopters

5. **Press:**
   - Pitch to tech blogs (TechCrunch, The Verge - "Apps" section)
   - Fitness media (BarBend, T-Nation, Breaking Muscle)

---

### 13.2 Pricing Strategy

**Free Tier:**
- 1 workout per week
- 100 exercises
- Basic logging
- Goal: Hook users, prove value

**Premium Tier:**
- $12.99/month (standard industry pricing)
- $99.99/year (save 23%, incentivize annual commitment)
- 7-day free trial (no credit card required upfront on iOS)

**Rationale:**
- Fitbod charges $12.99/month, Strong Premium $9.99/month → IronForge at $12.99 is competitive
- Annual plan drives retention (upfront commitment reduces churn)

**Future Pricing Experiments:**
- Lifetime license ($299.99 one-time) for power users
- Team/coach plans (V2, when social features launch)

---

## 14. Success Metrics (KPIs)

### 14.1 Product Metrics

**Engagement:**
- DAU/MAU ratio (target: >30%, indicating users train 2-3x per week)
- Workouts completed per week per active user (target: 3.5 average)
- Avg session duration during workout (target: 45-60 min)

**Retention:**
- Day 1 retention (target: 70% return next day after first workout)
- Day 7 retention (target: 50%)
- Day 30 retention (target: 60% for MVP, 70% for V1)

**Monetization:**
- Free-to-paid conversion rate (target: 15%)
- ARPU (average revenue per user): $12.99 × 15% = $1.95 per total user
- Monthly churn rate (target: <5%)
- LTV (lifetime value): $12.99 × (1 / 0.05) = $259 per subscriber

**Acquisition:**
- Organic downloads per week
- Cost per install (CPI) from paid ads (target: <$3 if running ads)
- App Store ranking in "Health & Fitness" category (target: Top 50)

---

### 14.2 Business Metrics

**Revenue:**
- MRR (monthly recurring revenue)
- ARR (annual recurring revenue)
- Target Year 1: 10K paying subscribers × $12.99 = $130K MRR, $1.56M ARR

**Costs:**
- Infrastructure (AWS): <$5K/month at 10K users
- Personnel: (depends on team size, outsource vs in-house)
- Marketing: 20% of revenue reinvested

**Profitability:**
- Target gross margin: 70% (after infrastructure, payment processing fees)

---

## 15. Roadmap Timeline

**Month 1-4 (MVP Development):**
- Weeks 1-4: Design (wireframes, high-fidelity mockups, brand identity)
- Weeks 5-16: Development (core features, workout generation, logging, recovery heatmap)
- Weeks 17-18: QA, bug fixes
- Week 19: Beta launch (TestFlight, 500 users)
- Week 20: Iterate based on feedback, prepare launch

**Month 5 (MVP Launch):**
- Week 1: App Store submission, approval
- Week 2: Public launch, press outreach, social media push
- Weeks 3-4: Monitor metrics, fix critical bugs, gather user feedback

**Month 6-8 (V1 Development):**
- Add Apple Watch, widgets, streaks/milestones, weekly reports, backend sync
- Continuous iteration on workout algorithm based on user data

**Month 9 (V1 Launch):**
- Push V1 update to App Store
- Marketing: "IronForge 2.0 - Now with Apple Watch and Milestones"

**Month 10-15 (V2 Planning & Development):**
- AI coaching model training
- Social features infrastructure
- Advanced analytics development

**Month 16+ (V2 Launch & Beyond):**
- Phased rollout of V2 features
- International expansion (localize to Spanish, Portuguese, German)
- Explore partnerships (gym chains, coaching platforms)

---

## 16. Appendix: References & Research

**Exercise Science Literature:**
- Schoenfeld, B. J. (2010). The mechanisms of muscle hypertrophy and their application to resistance training. *Journal of Strength and Conditioning Research*.
- Helms, E. R., et al. (2014). Recommendations for natural bodybuilding contest preparation: Resistance training. *Journal of Sports Medicine*.
- Zourdos, M. C., et al. (2016). Modified RPE scale for rating perceived exertion during resistance exercise. *PeerJ*.

**App Development Resources:**
- Apple Human Interface Guidelines (HIG)
- WWDC session videos on HealthKit, StoreKit 2, WidgetKit, ActivityKit
- Swift.org documentation

**Competitive Research:**
- Fitbod, Strong, JEFIT, Hevy app reviews and feature analyses
- Reddit user feedback threads (r/Fitness, r/weightroom)

---

## 17. Document Revision History

| Version | Date       | Author       | Changes                          |
|---------|------------|--------------|----------------------------------|
| 1.0     | 2026-02-11 | Product Team | Initial PRD draft for IronForge  |

---

**End of Product Requirements Document**

---

This PRD is a living document and will be updated as IronForge evolves. For questions or suggestions, contact the product team.

**Next Steps:**
1. Review and approve PRD with stakeholders
2. Begin design phase (wireframes, mockups)
3. Set up development environment and project repositories
4. Kick off MVP sprint planning
