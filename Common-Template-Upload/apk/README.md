# StrengthSpotter

## App Name

**StrengthSpotter**

## Description

StrengthSpotter is a character-strength discovery and personal growth application developed with Flutter. It helps users identify their natural strengths, apply them in study and work situations, complete daily challenges, record reflections, and monitor personal progress. The app works primarily with information stored locally on the user's device.

**Release:** StrengthSpotter 1.1.0  
**APK file:** `StrengthSpotter-1.1.0.apk`

## 5 Main Features

1. **Character Strengths Quiz**
   - Provides 12 interactive questions and shows the user's Top 5 strengths.
   - Results can be retaken and are saved for later use.

2. **Strength Library**
   - Contains 24 character strengths across 6 virtue categories.
   - Includes search, category filters, descriptions, benefits, and study/work tips.

3. **Personalised Activities and Daily Challenges**
   - Suggests strengths-based activities for study and work.
   - Creates three daily challenges based on the user's Top 5 strengths.

4. **Reflection and Journal**
   - Supports weekly reflections and a private daily journal.
   - Lets users record experiences, thoughts, achievements, and a 1-to-5 mood score.

5. **Progress Tracking and Achievements**
   - Displays weekly and monthly activity charts.
   - Shows strengths usage and streaks.
   - Awards achievement badges for completed actions and progress.

## Sequence of Coding

1. Created the Flutter project and configured Android and Web support.
2. Designed the app theme, reusable widgets, navigation, and bottom-navigation shell.
3. Added strength, quiz, activity, challenge, achievement, and study-planner data models.
4. Implemented account registration and login with local credential storage.
5. Developed the 12-question quiz and scoring service.
6. Added the 24-strength library, strength details, search, and category filters.
7. Built daily strength prompts, activities, challenges, and study tasks.
8. Added weekly reflections, mood tracking, and the daily journal.
9. Implemented progress charts, streak calculation, and achievement badges.
10. Added reminders, light/dark/system themes, layout settings, data export, and account controls.
11. Tested core services and widgets, fixed issues, and created the Android release APK.

## Technical Aspects

- **Framework:** Flutter
- **Language:** Dart
- **Target Platforms:** Android, with supporting Web and build configuration
- **UI:** Material components, responsive layouts, custom widgets, charts, and themes
- **State Management:** `ChangeNotifier` with `AppScope`
- **Local Database/Storage:** `shared_preferences`
- **Authentication:** Local account records with salted password hashes
- **Password Security:** SHA-256 hashing combined with a randomly generated per-account salt
- **Notifications:** Android native notification service for configurable daily reminders
- **Data Features:** JSON-based snapshot storage and JSON progress export
- **Main Dependencies:** Flutter SDK, `shared_preferences`, `crypto`, `material_ui`
- **Minimum Dart SDK:** Dart 3.4.0
- **Release Version:** 1.1.0 (`versionCode` 2)
- **Testing:** Flutter widget and service unit tests

## Outcomes

- Helps users identify and understand their natural character strengths.
- Converts strengths knowledge into practical study and work actions.
- Encourages regular reflection, habit formation, and self-awareness.
- Provides a clear view of completed actions, streaks, strengths usage, and achievements.
- Keeps progress and journal data available on the user's device.
- Gives students and working users personalised goals instead of general activity suggestions.

## How the End User Can Use It

1. Install the APK and open StrengthSpotter.
2. Complete onboarding and create a local account.
3. Open the **Quiz** tab and answer 12 questions.
4. View the Top 5 strengths and open each strength for study/work suggestions.
5. Complete the personalised daily challenge or choose an activity.
6. Use the **Planner** and **Journal** to organise study tasks and record experiences.
7. Check **Dashboard**, weekly/monthly charts, streaks, and achievements.
8. Use Settings to change the theme, layout density, reminder time, or privacy options.

The app is mainly intended for students, professionals, and anyone interested in positive psychology, self-reflection, or personal development.

## Workflow

```text
App Launch
   |
   v
Splash Screen -> Onboarding -> Registration/Login
                                   |
                                   v
                    Character Strengths Quiz
                                   |
                                   v
                    Top 5 Strengths Generated
                                   |
                                   v
          Daily Prompts + Personalised Challenges
                                   |
                   +---------------+----------------+
                   |               |                |
                   v               v                v
             Complete Activity  Add Study Task  Write Journal
                   |               |                |
                   +---------------+----------------+
                                   |
                                   v
                    Strength Logs / Progress Saved
                                   |
                                   v
              Charts + Streaks + Achievement Badges
                                   |
                                   v
                         Weekly Reflection
```

## Feature Enhancements

- Cloud backup and account synchronisation across devices.
- Data encryption for journal entries and private profile information.
- More strength assessments and deeper personalised recommendations.
- AI-assisted reflection summaries and action suggestions.
- Push notifications for missed challenges and scheduled tasks.
- Calendar and reminder application integration.
- Social or mentor sharing with strict user-controlled privacy.
- Team and classroom dashboards for study or workplace groups.
- Export of reports as PDF or spreadsheet files.
- Improved accessibility, localisation, and multi-language support.
- Optional cloud leaderboard or community challenges.

## Installation

1. Transfer `StrengthSpotter-1.1.0.apk` to an Android device.
2. Enable **Install unknown apps** for the file manager or browser used to open the APK.
3. Open the APK and select **Install**.
4. Launch **StrengthSpotter** from the app drawer.

For a connected Android device, the APK can also be installed from a terminal:

```powershell
adb install -r .\StrengthSpotter-1.1.0.apk
```
