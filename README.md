<<<<<<< HEAD
# StrengthSpotter — Native Android Application

A complete, working **Kotlin + Jetpack Compose + Room + Material 3** Android app for character-strengths and positive psychology. This is a native Android Studio project (not a website/mockup/prototype).

## What is included
- Full Android Studio/Gradle source project (`app/`, Gradle wrapper, Kotlin DSL).
- Room database for local data storage (accounts, profiles, quiz/questions/answers/results, strengths, prompts, activities, reflections, progress, favorites, feedback, challenges).
- Secure local authentication (salted PBKDF2-HMAC-SHA256 password hashing; no plain-text passwords).
- Encrypted session storage (EncryptedSharedPreferences) for automatic login session.
- Local reminder notifications (WorkManager + notification channel; POST_NOTIFICATIONS permission declared for Android 13+).
- Unit tests for validation, catalog integrity, scoring, streaks, and badge logic.

## Core features (35)
1. Animated professional splash screen.
2. Attractive welcome screen.
3. User registration (username, email, password, confirm password).
4. Secure login with registered credentials.
5. Username input/validation.
6. Email format + duplicate-email validation.
7. Password confirmation + strength rules (8+ chars, letter + number).
8. Secure on-device authentication (salted PBKDF2 hash verification).
9. Persistent user profile storage (Room).
10. Interactive 25-question character-strength quiz.
11. 25 quiz questions (meets “20+” requirement).
12. Automatic quiz scoring.
13. Top 5 strengths result screen with scores.
14. 24 strength categories/descriptions/details (meaning, benefits, example, study/work use, improvement suggestion).
15. Daily motivational prompts (personalized by Top 5 strengths).
16. Strength-based study activities.
17. Strength-based work activities (teamwork/communication/problem solving).
18. Daily activity goal setting.
19. Quiz history (saved results).
20. Daily challenges (personalized daily strength challenge, completable, tracked).
21. Reminder notifications (local daily reminder; user can enable/disable and set time).
22. Favourite strengths (mark/unmark, view list).
23. Feedback section (rating + message saved locally per user).
24. Privacy and settings screen.
25. Complete navigation and testing (Compose navigation + unit tests; manual flow verified by build/tests).
26. User registration database — registered user details stored securely in Room.
27. Login authentication — login with registered credentials.
28. User data storage — name, email, profile info saved.
29. Automatic login session — remembered securely (encrypted shared preferences).
30. Password management — change password and password reset/recovery flow.
31. Personal progress database — quiz results and weekly progress stored.
32. User dashboard storage/display — previously saved info displayed after login.
33. Data update — edit/update profile and settings.
34. Logout function — securely ends current session.
35. Data backup and recovery — export/import local JSON backup.

## Security & privacy
- Passwords are **never stored in plain text**. Passwords are hashed with PBKDF2WithHmacSHA256 (120,000 iterations, per-account random salt) and compared in constant time.
- Password reset requires matching account email + username recovery verification (hashed recovery token) before setting a new password.
- Session ID is stored in **EncryptedSharedPreferences** (AndroidX Security Crypto, MasterKey AES256_GCM).
- All user data is stored locally on-device in Room (`strengthspotter.db`). No server, no analytics, no ads, no tracking.
- No malware/spyware. No unnecessary permissions. Only `POST_NOTIFICATIONS` is declared for optional local reminders.
- Trusted dependencies: AndroidX/Jetpack, Compose BOM, Room, Kotlin coroutines, AndroidX Security Crypto, WorkManager (all from Google Maven).

## Data stored (Room entities)
- `account_records` (email, salted password hash, recovery hash)
- `user_profiles` (username/email/bio/goal/reminder settings)
- `quiz_questions`, `quiz_answers`, `quiz_results`
- `character_strengths`, `daily_prompts`
- `activities`, `saved_activities`
- `weekly_reflections`, `progress_history`
- `favorite_strengths`, `feedback_entries`, `daily_challenges`

## Build & test (Android Studio)
1. Open the `StrengthSpotter-Native` folder in Android Studio.
2. Use JDK 17 / AGP compatible JDK.
3. Sync Gradle.
4. Run unit tests: `./gradlew testDebugUnitTest` (Windows: `.\gradlew.bat testDebugUnitTest`).
5. Build debug APK for local testing: `./gradlew assembleDebug`.
6. Run on device/emulator (minSdk 26).

## Test checklist (manual)
- Register a new user (validation + duplicate email blocked).
- Login with correct/incorrect credentials.
- Close and reopen app: session should auto-login and show saved profile/dashboard data.
- Take quiz (25 questions), view Top 5, confirm quiz history saved.
- Complete daily challenge and an activity; confirm progress/streak updates.
- Add weekly reflection; confirm it appears in history.
- Mark favourite strengths; submit feedback.
- Change password, logout, login with new password.
- Reset password from login screen using registered email+username.
- Export backup JSON, clear/reinstall or use restore flow, import JSON.
- Enable reminder (grant notification permission on Android 13+).

## Notes
- Release APK generation was intentionally not performed during this stage per instructions.
- Reminder notifications are local; on Android 13+ the user must allow notification permission.
=======
ï»¿# StrengthSpotter (Web App)

A complete, fully functional **StrengthSpotter** web application (Mental Well-being & Positive Psychology) built with **HTML, CSS, and JavaScript**.

## Features
- Welcome page with StrengthSpotter logo and introduction
- User registration and login (localStorage)
- Interactive 20-question character strengths quiz (multiple choice)
- Automatic scoring and Top 5 character strengths
- Strength descriptions (24 strengths) with search/filter
- Daily motivational strength prompts and positive psychology tips
- Daily study-related and work-related strength activities (mark complete)
- Weekly reflection + reflection history
- Personal dashboard
- Progress charts/statistics and weekly achievement summary
- Profile management (edit name/email/goal/bio, export data, delete local account)
- Contact & feedback form (saved locally) + Help/About pages
- Restart quiz option
- Responsive navigation/menu for desktop and mobile browsers

## Tech
- HTML + CSS + JavaScript (no backend)
- Data persistence via `localStorage`
- Works in modern browsers (including Android mobile browsers)

## Run locally
1. Open this folder.
2. Double-click `index.html` (or open it in any modern browser).

No build step required.

## Files
- `index.html` â€” app structure/pages
- `styles.css` â€” responsive UI styling
- `app.js` â€” app logic, quiz scoring, storage, charts, interactions
- `README.md` â€” this file

## Notes
- This is a positive-psychology self-reflection tool (not a clinical/medical diagnosis).
- Accounts/data are stored locally in the browser on the same device.
>>>>>>> 953b5d49717ac024df3100f99a7e15c181f7db7f
