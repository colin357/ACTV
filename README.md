# ACTV - Family & Friend Fitness Competition App

**ACTV** is an iOS-first fitness competition app that lets users create or join groups, log workouts, earn weekly achievements, and compete on leaderboards with friends and family.

## Features

### Core Features
- **User Authentication**: Sign in with Apple ID or Email
- **Group Competition**: Create or join groups with unique invite codes
- **Workout Logging**: Track Strength, Cardio, Sport, and Other workouts with duration, steps, calories, and notes
- **Achievement System**: Earn badges for weekly and lifetime milestones
- **Leaderboards**: Compete with group members on weekly and all-time leaderboards
- **AI Coach (Premium)**: AI workout planner and form feedback (scaffolded)

### Weekly Competition Loop
- Week starts Monday at 00:00:00 (normalized in user's timezone)
- Weekly achievements reset each week
- Leaderboard rankings based on: achievements → workouts → total minutes

### 8 Achievement Definitions

**Weekly Achievements:**
1. **Weekly Champ**: Complete 5 workouts this week
2. **Step Master**: Reach 50,000 steps this week
3. **Cardio King**: Log 150+ cardio minutes this week
4. **Gym Hero**: Complete 3 strength workouts this week
5. **Consistency**: Workout on 4 different days this week

**Lifetime Achievements:**
6. **First Workout**: Log your first workout
7. **25 Workouts**: Complete 25 total workouts
8. **1000 Minutes**: Log 1000 total minutes of activity

## Tech Stack

- **Frontend**: SwiftUI (iOS 17+)
- **Architecture**: MVVM + async/await
- **Backend**: Supabase (Postgres + Auth + Storage)
- **Payments**: StoreKit 2 (sandbox-ready)
- **Local Storage**: UserDefaults for lightweight settings

## Project Structure

```
ACTV/
├── App/
│   ├── ACTVApp.swift          # App entry point
│   └── ContentView.swift      # Root view with onboarding logic
├── Features/
│   ├── Home/                  # Dashboard with stats & achievements
│   ├── Leaderboard/           # Weekly/all-time rankings
│   ├── Workouts/              # Log & view workouts
│   ├── AICoach/               # Premium features (AI planner, form feedback)
│   └── Onboarding/            # Sign in + group setup
├── Models/
│   ├── User.swift
│   ├── Group.swift
│   ├── Workout.swift
│   └── Achievement.swift
├── Services/
│   ├── AuthService.swift      # User authentication
│   ├── APIService.swift       # Backend API calls
│   ├── AchievementEngine.swift # Achievement checking & awarding
│   ├── PurchaseService.swift  # StoreKit 2 integration
│   ├── StorageService.swift   # Video upload for form feedback
│   └── DateUtilities.swift    # Week calculations
├── UIComponents/
│   ├── Cards/                 # StatsCard, ProgressCard
│   ├── Badges/                # AchievementBadgeView
│   └── Common/                # AvatarView, CustomSegmentedControl
├── Resources/
│   └── DesignTokens.swift     # Design system (colors, spacing, typography)
└── Tests/
    ├── DateUtilitiesTests.swift
    └── AchievementEngineTests.swift
```

## Setup Instructions

### Prerequisites
- Xcode 15.0+ (for iOS 17 support)
- macOS Ventura or later
- Active Apple Developer account (for testing StoreKit and Sign in with Apple)
- Supabase account (free tier works)

### 1. Supabase Setup

#### Create a Supabase Project
1. Go to [supabase.com](https://supabase.com) and create a new project
2. Note your **Project URL** and **Anon Key** from Settings → API

#### Run Database Migrations
1. Open the Supabase SQL Editor
2. Copy and paste the entire contents of `supabase-schema.sql`
3. Execute the script to:
   - Create all tables (users, groups, workouts, achievements, etc.)
   - Set up Row Level Security (RLS) policies
   - Seed achievement definitions
   - Create storage bucket for form videos

#### Verify Setup
Run these queries to verify:
```sql
-- Should return 8 achievement definitions
SELECT COUNT(*) FROM achievement_definitions;

-- Should show all tables
SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public';
```

### 2. Xcode Project Setup

#### Open Project
```bash
cd ACTV
open ACTV.xcodeproj
```

#### Configure Supabase Credentials
Add your Supabase credentials as environment variables:

1. Edit Scheme: Product → Scheme → Edit Scheme
2. Select "Run" → "Arguments" tab
3. Add Environment Variables:
   - `SUPABASE_URL`: Your project URL (e.g., `https://xxxxx.supabase.co`)
   - `SUPABASE_ANON_KEY`: Your anon/public key

**Alternative**: Create a `Config.plist` file with these keys and load them in `SupabaseClient.swift`

#### Configure Bundle Identifier
1. Select ACTV target → Signing & Capabilities
2. Update Bundle Identifier to your unique ID (e.g., `com.yourname.actv`)
3. Select your Team

#### Enable Sign in with Apple
1. In Signing & Capabilities, click "+ Capability"
2. Add "Sign in with Apple"
3. This requires a paid Apple Developer account

### 3. Configure StoreKit (Optional for Testing)

#### Create StoreKit Configuration File
1. File → New → File → StoreKit Configuration File
2. Name it `Products.storekit`
3. Add a subscription product:
   - Product ID: `com.actv.premium.monthly`
   - Reference Name: "ACTV Premium"
   - Price: $9.99/month

#### Enable StoreKit Testing
1. Edit Scheme → Run → Options
2. Select `Products.storekit` for StoreKit Configuration

### 4. Run the App

```bash
# Build and run in simulator
cmd + R

# Or via command line
xcodebuild -scheme ACTV -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## Development Tips

### Mock Authentication
The app currently uses mock authentication for quick development. To enable real Supabase Auth:

1. Uncomment and implement full Auth flow in `AuthService.swift`
2. Install [supabase-swift](https://github.com/supabase/supabase-swift):
   ```
   dependencies: [
       .package(url: "https://github.com/supabase/supabase-swift.git", from: "2.0.0")
   ]
   ```

### Toggle Premium for Testing
In development builds, the AI Coach paywall includes a "Toggle Premium (Dev Only)" button to test premium features without purchasing.

### Seed Test Data
Create a script or use Supabase SQL Editor to insert test users, groups, and workouts:

```sql
-- Insert test user
INSERT INTO users (id, name) VALUES ('test-user-1', 'Test User');

-- Insert test group
INSERT INTO groups (id, name, created_by, invite_code)
VALUES ('test-group-1', 'Test Family', 'test-user-1', 'TEST01');

-- Add user to group
INSERT INTO group_members (group_id, user_id, role)
VALUES ('test-group-1', 'test-user-1', 'admin');

-- Insert test workouts
INSERT INTO workouts (user_id, group_id, type, duration_minutes, created_at)
VALUES ('test-user-1', 'test-group-1', 'Strength', 45, NOW());
```

## Running Tests

```bash
# Run all tests
cmd + U

# Or via command line
xcodebuild test -scheme ACTV -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

Tests cover:
- Date utilities (week start calculation, unique days)
- Achievement engine (earning, threshold checks, duplicate prevention)

## Design System

The app uses a consistent design system defined in `DesignTokens.swift`:

- **Colors**: Primary, Accent, Achievement tiers (common/rare/legendary)
- **Spacing**: xs (4) → sm (8) → md (16) → lg (24) → xl (32) → xxl (48)
- **Corner Radius**: sm (8) → md (12) → lg (16) → xl (24)
- **Typography**: SF Rounded font with semantic sizes
- **Shadows**: sm, md, lg presets

## Production Hardening Checklist

Before launching to production, complete these tasks:

### Backend & Security
- [ ] Replace mock authentication with real Supabase Auth
- [ ] Implement proper Apple Sign In with ASAuthorizationController
- [ ] Add email magic link authentication flow
- [ ] Test all RLS policies thoroughly
- [ ] Set up Supabase Edge Functions for sensitive operations
- [ ] Add rate limiting on API endpoints
- [ ] Implement proper error logging (e.g., Sentry)
- [ ] Add backend validation for all user inputs

### Features
- [ ] Implement actual video upload to Supabase Storage
- [ ] Build AI workout planner (integrate with OpenAI API or similar)
- [ ] Build form feedback analysis (ML Kit or cloud-based)
- [ ] Add push notifications for achievements & weekly summaries
- [ ] Implement group chat or comments (if desired)
- [ ] Add social sharing for achievements
- [ ] Build profile editing flow
- [ ] Add workout editing/deletion

### Payments
- [ ] Complete StoreKit 2 integration with real products
- [ ] Set up server-side receipt validation
- [ ] Implement subscription management UI
- [ ] Add restore purchases flow
- [ ] Handle subscription renewal/cancellation
- [ ] Implement free trial period
- [ ] Add promotional offers

### Performance & Polish
- [ ] Add proper loading skeletons
- [ ] Implement image caching for avatars
- [ ] Optimize database queries (add indexes)
- [ ] Add proper offline support with local caching
- [ ] Implement proper error boundaries
- [ ] Add haptic feedback throughout
- [ ] Create onboarding tutorial/tooltips
- [ ] Add accessibility labels and hints
- [ ] Test with VoiceOver
- [ ] Support Dynamic Type properly

### Analytics & Monitoring
- [ ] Integrate analytics (Mixpanel, Amplitude, etc.)
- [ ] Track key events (signups, workouts logged, achievements earned)
- [ ] Set up crash reporting (Crashlytics, Sentry)
- [ ] Monitor backend performance
- [ ] Set up alerts for errors

### App Store
- [ ] Create app icon (1024×1024)
- [ ] Prepare screenshots for all device sizes
- [ ] Write App Store description & keywords
- [ ] Create privacy policy
- [ ] Create terms of service
- [ ] Submit for App Review
- [ ] Set up TestFlight for beta testing

## License

MIT License - feel free to use this as a starting point for your own fitness app!

## Support

For questions or issues:
1. Check Supabase logs for backend errors
2. Review Xcode console for client-side errors
3. Verify RLS policies if data isn't appearing
4. Test network connectivity

---

Built with ❤️ using SwiftUI and Supabase
