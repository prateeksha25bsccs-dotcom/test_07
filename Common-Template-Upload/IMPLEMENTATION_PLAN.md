# Implementation Plan — StrengthSpotter

## Goal (restated)
**Domain:** Mental well-being (Positive Psychology) — character strengths.

**Statement:** StrengthSpotter is a character-strengths mobile app grounded in positive psychology. Users register and log in, discover their top character strengths through a short interactive quiz, and apply them in their studies and work through daily prompts, targeted activities and weekly reflections.

**Outcome:** A complete, installable Android APK that opens to an attractive welcome/home page; lets a user register and sign in, take a 12-question strengths quiz, see their Top 5 strengths with category descriptions, receive daily motivational/strength prompts, complete study-related and work-related strength activities, do a weekly reflection, and view a personal dashboard with quiz results and progress reports — all saved on-device.

**App name:** StrengthSpotter
**Package id:** `com.example.strengthspotter` (`flutter create . --project-name strengthspotter --org com.example --platforms=android,web`)
**Working folder:** `Source-Code/`
**Template:** `Common-Template` (this workspace)
**Git remote:** `https://github.com/SOCS-Elite-WR-2027/Common-Template.git` (keep current origin, per user)

---

## The 10 features → screens

| # | Requested feature | Where it lives |
|---|---|---|
| 1 | Attractive welcome and home page | `WelcomeScreen` (first launch / signed-out) + `HomeScreen` (Today) |
| 2 | User registration and login | `AuthScreen` (register / sign in, local account) |
| 3 | Interactive strength quiz | `QuizScreen` (12 questions, animated progress, Likert choices) |
| 4 | Display top 5 strengths | `QuizResultScreen` + `DashboardScreen` |
| 5 | Strength top categories with descriptions | `StrengthsCatalogScreen` / `QuizResultScreen` (12 VIA-inspired categories) |
| 6 | Daily motivational and strength prompts | `HomeScreen` (daily prompt + motivational quote) |
| 7 | Study-related strength activities | `ActivitiesScreen` → Study tab (checklist + log) |
| 8 | Work-related strength activities | `ActivitiesScreen` → Work tab (checklist + log) |
| 9 | Weekly reflection strength activities | `ReflectScreen` (guided reflection + most-used strengths) |
| 10 | Personal dashboard with quiz results and progress reports | `DashboardScreen` (scores, usage bars, streak, activity counts) |

**Bottom navigation items (5):** `Home`, `Quiz`, `Activities`, `Reflect`, `Dashboard`
`Welcome`, `Auth`, `QuizResult` and `Strengths` are pushed/routed screens (Strengths reachable from Home and Dashboard).

---

## Design & UX
- **Palette:** purple (`#6750A4` / `#7C4DFF`), blue (`#2563EB` / `#3B82F6`), white (`#FFFFFF`) with soft lavender/ice-blue surfaces. Dark theme keeps the same purple-blue identity with deep indigo surfaces.
- **Theme:** Material 3 (`useMaterial3: true`), light + dark (`ThemeMode.system`, override in Dashboard).
- **UI:** modern rounded cards, gradient hero banner, animated quiz progress bar, pill-shaped strength chips, interactive buttons with clear feedback, inline progress bars (no external chart package).
- **Layout:** responsive `LayoutBuilder`/`SingleChildScrollView` + constrained width so phones, tablets and Chrome desktop preview all look clean; safe-area aware; readable typography.

---

## Data model & local persistence (offline-first, per user)

All data stays on-device — no backend or API keys needed.

| Model | Fields |
|---|---|
| `UserAccount` | `id`, `name`, `email`, `passwordHash` (SHA-256 + salt), `createdAt` |
| `Strength` | `id`, `name`, `category`, `description`, `studyTip`, `workTip`, `colorIndex` |
| `QuizQuestion` | `id`, `prompt`, `strengthId` (12 questions, one per strength) |
| `QuizResult` | `takenAt`, `scores` (`Map<String,int>`), `topStrengthIds` (`List<String>`) |
| `StrengthLog` | `id`, `date`, `strengthId`, `context` (`study`/`work`/`life`), `activityTitle`, `note` |
| `WeeklyReflection` | `weekStart`, `wins`, `challenge`, `mood`, `note`, `createdAt` |
| `UserSnapshot` | `account`, `quizResults`, `logs`, `reflections`, `completedActivities`, `themeMode` |

- **Storage:** `shared_preferences` with keys `strengthspotter_v1_accounts` (registered accounts) and `strengthspotter_v1_data_<accountId>` (per-user results, logs, reflections, activity completions, theme). Loaded on startup; saved on every mutation; works on Android and Web.
- **Auth:** local registration validates name/email/password, hashes password with SHA-256 + per-user salt, stores account, and opens signed-in session. Login verifies credentials; sign out returns to Welcome. Clearly labelled "saved on this device".
- **Scoring:** 1–5 Likert agreement; normalized 0–100; Top 5 ranked by score (stable catalog tie-break). History of quiz attempts retained for progress reports.
- **Activities:** curated study and work activity cards linked to each of the 12 strengths; tapping "Mark done" logs a `StrengthLog` and increments progress.
- **Weekly usage:** logs filtered by ISO week (Mon–Sun) and tallied by `strengthId` to drive reflection summary, most-used bars and dashboard reports.
- **Daily prompt:** deterministic by date + user's top strength so it is stable per day and rotates over the week.

---

## Folder-by-folder structure for `lib/`

```text
lib/
  main.dart                          # entry point, SharedPreferences init, AppController
  app/
    strength_spotter_app.dart        # MaterialApp, routes, themes
    shell_screen.dart                # 5-item NavigationBar shell
  theme/
    app_theme.dart                   # purple/blue/white M3 light + dark themes
  models/
    user_account.dart                # registration/login model + password hashing
    strength.dart                    # 12 strengths + category descriptions
    quiz_question.dart               # quiz item model
    quiz_result.dart                 # scores + Top 5 helpers
    strength_log.dart                # StrengthLog + LogContext enum
    weekly_reflection.dart           # reflection model
    user_snapshot.dart               # per-user persisted state + JSON
  data/
    strengths_catalog.dart           # 12 VIA-inspired strengths, descriptions, tips
    quiz_questions.dart              # 12 short quiz items
    daily_prompts.dart               # daily motivational quotes + strength prompts
    activities_catalog.dart          # study & work activity cards per strength
  services/
    local_storage.dart               # SharedPreferences load/save (accounts + snapshots)
    auth_service.dart                # register, login, sign out, validation
    scoring_service.dart             # quiz scoring, normalized scores, Top 5
    reflection_service.dart          # weekly tallies, week range, daily prompt
  state/
    app_controller.dart              # ChangeNotifier: auth, quiz, logs, reflections, theme
  screens/
    welcome_screen.dart              # feature 1: hero welcome + get started / login
    auth_screen.dart                 # feature 2: registration & login form
    home_screen.dart                 # features 1 & 6: home, daily prompt, streak
    quiz_screen.dart                 # feature 3: interactive 12-question quiz
    quiz_result_screen.dart          # features 4 & 5: Top 5 + descriptions
    strengths_screen.dart            # feature 5: all 12 strength categories
    activities_screen.dart           # features 7 & 8: Study / Work activity tabs
    reflect_screen.dart              # feature 9: weekly reflection + most-used
    dashboard_screen.dart            # feature 10: results, reports, theme, sign out
  widgets/
    strength_chip.dart               # pill badge
    strength_bar.dart                # score/usage bar
    section_card.dart                # consistent card container
    empty_state.dart                 # friendly empty state
    gradient_header.dart             # purple-blue hero header
```

Tests in `test/`:
```text
test/
  auth_service_test.dart             # validation, hash/verify, duplicate email
  scoring_service_test.dart          # scoring, normalized scores, Top 5
  reflection_service_test.dart       # weekly filtering, tallies, daily prompt
  user_snapshot_test.dart            # JSON round-trip
  widget_test.dart                   # welcome → register → home → quiz smoke test
```

---

## Milestones M1–M6

| Milestone | Delivers (features) | Screenshot | Verification |
|---|---|---|---|
| **M1** | Flutter project + Android config, purple/blue/white M3 themes, Welcome & Auth screens (register/login), 5-item bottom nav, offline storage & 12-strength data | `assets/screenshots/01-welcome.png` | `flutter analyze`, `flutter test`, real Chrome screenshot |
| **M2** | Interactive 12-question quiz, scoring service, Top 5 results + 12 strength categories with descriptions (features 3, 4, 5) | `assets/screenshots/02-quiz-results.png` | `flutter analyze`, `flutter test`, screenshot |
| **M3** | Home page with daily motivational & strength prompts, streak and quick actions (features 1, 6) | `assets/screenshots/03-home-prompts.png` | `flutter analyze`, `flutter test`, screenshot |
| **M4** | Study-related & work-related strength activities with functional check-off and logging (features 7, 8) | `assets/screenshots/04-activities.png` | `flutter analyze`, `flutter test`, screenshot |
| **M5** | Weekly reflection flow + automatic most-used strengths summary (feature 9) | `assets/screenshots/05-reflection.png` | `flutter analyze`, `flutter test`, screenshot |
| **M6** | Personal dashboard with quiz results & progress reports, theme toggle, final polish and tests (feature 10) + real APK build | `assets/screenshots/06-dashboard.png` | `flutter analyze`, `flutter test`, `flutter build apk --release`, screenshot |

Each milestone is a working increment following the two-commit checkpoint workflow (change + `docs(changelog)`); no commits without explicit user approval.

---

## Verification & release
- `flutter analyze` → 0 errors; `flutter test` → all pass, at every milestone and finally.
- `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` copied to `apk/StrengthSpotter-1.0.0.apk` (installable Android APK, final deliverable).
- `flutter build appbundle --release` → `apk/StrengthSpotter-1.0.0.aab` if toolchain permits.
- Screenshots from real Chrome run (`flutter run -d chrome --web-port=8080`) into `assets/screenshots/NN-short-name.png`.

## Risks / open questions
1. **Toolchain install in progress:** Flutter SDK, OpenJDK 17 and Android command-line tools are being installed into `C:\Users\prateeksha\AppData\Local\DevTools` (no admin required). If installation fails, APK generation is blocked and I will report plainly.
2. **Registration is on-device** (no cloud server/credentials provided): accounts and progress are stored locally on the phone. If cloud sync is wanted later, Supabase credentials would be needed.
3. **Screenshots capture the whole primary screen** — Chrome must be focused/maximized; if capture fails I will write "screenshot not captured" rather than fabricate one.
4. **Commit checkpoints:** all commits require your explicit "yes"; currently `IMPLEMENTATION_PLAN.md` is written but uncommitted.
5. Strengths content is VIA-inspired for self-reflection, not a clinical assessment.

---

## Step 2 approval requested
Full 10-feature spec incorporated. Please approve this plan (or note changes) and confirm the pending commit of `IMPLEMENTATION_PLAN.md`.
