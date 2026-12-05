# ClearPath Native Android App — Architecture & Build Blueprint

> **Isolated Workspace Folder**: `mobile/` (keeps existing `client/`, `server/`, and `database/` untouched)  
> **Primary Deliverable**: Standalone installable & shareable Android **`.apk`** (`build/app/outputs/flutter-apk/app-release.apk`)  
> **Recommended Framework**: **Flutter 3.44.8 + Dart 3.12.2** (already installed locally with Android SDK `android-35`/`36`/`37` and Android Studio JBR)

---

## 1. Framework Comparison (Why Flutter Is Recommended Here)

| Criterion | Flutter (Recommended) | React Native (Expo / CLI) |
| :--- | :--- | :--- |
| **Local Host Readiness** | **Pre-installed on this PC** (`Flutter 3.44.8`, `Dart 3.12.2`, Android SDK `35/36/37`, Android Studio JBR) | Requires heavy Metro + C++/CMake/NDK autolinking setup or Expo EAS cloud queue |
| **APK Generation Speed** | Local `flutter build apk --release` builds a direct shareable `.apk` in minutes with zero cloud login/queue | EAS Build free tier queues online; local RN Windows C++/NDK builds are error-prone under Java 26 |
| **Runtime UI Smoothness** | Compiles AOT to ARM64 native + GPU Impeller engine (60–120fps scrolling, zero JS bridge lag) | JS thread ↔ Shadow Tree bridge overhead on heavy 82-card animated lists & modals |
| **Offline & Backend Reuse** | Calls existing Express REST API (`server/`) + Supabase + bundles `careers/traits/degrees` JSON locally | Shares JS utility logic directly, though UI (`DOM`/`Tailwind`) must still be rewritten for native views |

*(Note: Backend, database, authentication, OTP emails, AI mentorship, and scoring stay **100% shared** with `server/` and `database/` — only the mobile frontend lives inside `mobile/`.)*

---

## 2. Host Toolchain Detected

- **Flutter SDK**: `C:\flutter_windows_3.44.8-stable\flutter\bin\flutter.bat` (`Flutter 3.44.8`, `Dart 3.12.2`)
- **Android SDK**: `C:\Users\shri0\AppData\Local\Android\Sdk` (`platforms`: `android-35`, `android-36`, `android-37.0`; `build-tools`: `36.0.0`; `platform-tools`, `ndk`, `licenses`)
- **JDK Note**: Global PATH uses `Java 26.0.2`, while Android Studio provides compatible **JBR** at `C:\Program Files\Android\Android Studio\jbr`. During Gradle `.apk` builds, `JAVA_HOME` / `org.gradle.java.home` will be scoped cleanly to Android Studio's JBR so Gradle compiles smoothly.

---

## 3. Complete `mobile/` Folder Structure (To Be Built in Next Step)

```
mobile/
├── ANDROID_APP_STRUCTURE.md          # This architectural specification & build plan
├── scripts/
│   └── sync_data_to_assets.mjs       # Exports 82 careers, 36 traits (9 sectors), 41 degrees & resources from client/src/data/ -> mobile/assets/data/*.json
├── android/                          # Native Android Gradle config, AndroidManifest.xml (INTERNET permission, deep links), app icon & signing
├── assets/
│   ├── data/
│   │   ├── careers.json              # All 82 verified careers (synced from careersData.js)
│   │   ├── traits.json               # 36 aptitude dimensions + 10 industry presets (synced from traitsData.js)
│   │   ├── degrees.json              # 41 degree tracks across 6 categories (synced from degreesData.js)
│   │   └── resources.json            # Featured curated resources (synced from resourcesData.js)
│   └── images/                       # ClearPath app icon, splash logo & branding assets
├── lib/
│   ├── main.dart                     # App entrypoint, theme, global providers & route shell
│   ├── config/
│   │   ├── app_config.dart           # API Base URL (Render / Local LAN), Supabase URL/Anon Key, storage keys
│   │   └── app_theme.dart            # ClearPath mobile design system (Cobalt #1D4ED8, Slate palette, pastel chromatic tab borders, native smooth spring animations)
│   ├── models/
│   │   ├── career.dart               # Career, RoadmapPhase, Course, Guide, Video, Editorial models
│   │   ├── trait.dart                # TraitCategory, TraitDimension, ArchetypePreset, AssessmentResult models
│   │   ├── resource_item.dart        # ResourceItem model
│   │   └── user_profile.dart         # User, Profile, Bookmark & ChatMessage models
│   ├── services/
│   │   ├── api_service.dart          # HTTP REST client targeting /api/* + automatic offline calculateLocalAssessment parity fallback
│   │   ├── local_storage_service.dart# Persistent SharedPreferences storage (auth token, saved careers, 36 scores, checklist ticks, scratchpad, Kanban stages)
│   │   ├── career_scoring_engine.dart# Exact Dart port of 36-dimension Domain-Gated Contrastive Scoring Engine (>=38% cutoff, Top 10 cap)
│   │   └── youtube_helper.dart       # Verified single-video ID/URL extractor & in-app/external launch helpers
│   ├── providers/
│   │   ├── auth_provider.dart        # Login, 2-step Brevo 6-digit OTP registration, password reset & profile sync
│   │   ├── assessment_provider.dart  # 36-trait neutral 3/10 state, presets, Top 10 computation & cloud bookmark sync
│   │   └── chat_provider.dart        # AI Career Advisor state + dynamic career-specific suggested questions
│   ├── screens/
│   │   ├── shell_screen.dart         # Material 3 Bottom Navigation Bar (Home, Quiz, Careers, Resources, Workspace) + Floating AI Advisor FAB
│   │   ├── home_screen.dart          # Mobile hero overview, live 3-slider quick match preview & featured careers
│   │   ├── assessment_screen.dart    # 9-sector horizontal selector, 10 one-tap presets, 1-10 sliders/chips & Top 10 matched results
│   │   ├── careers_screen.dart       # Industry carousel strip, multi-filter sheet (INR/USD, Govt/Private), 82-career cards & 2-career comparison modal
│   │   ├── career_detail_screen.dart # Tabbed Dossier (Editorial Prose + Master's Library), Interactive 4-Phase Checklist, In-App YouTube Player + Direct URL + Copy + Courses & Guides
│   │   ├── resources_screen.dart     # Top-right "Search on YouTube", industry strip, Per-Career Matrix & type filters (Videos, Roadmaps, Courses, Guides)
│   │   ├── mentor_screen.dart        # Full-screen AI Career Advisor with Focus Career dropdown, clean parsed responses (no raw ###/**) & career-dynamic question chips
│   │   ├── dashboard_screen.dart     # Mobile Notion workspace (Pipeline stages, Academic Checklist, Scratchpad, Diagnostic summary, Profile & Security)
│   │   └── auth_screen.dart          # Sign In, 2-step Academic Register + 6-box OTP paste verification & Forgot Password OTP flow
│   └── widgets/
│       ├── chroma_pill_tab.dart      # Lag-free GPU pastel chromatic border selector strip
│       ├── in_app_video_sheet.dart   # Bottom sheet / modal YouTube video player showing direct YouTube link + Copy + Search on YouTube + Courses/Guides tabs
│       ├── roadmap_sheet.dart        # Quick 4-phase roadmap bottom sheet modal
│       ├── formatted_ai_message.dart # Clean native parser rendering headings, bullet lists, tables & steps without raw markdown symbols
│       └── career_card.dart          # Compact tactile career card with Bookmark, Quick Video, Roadmap & Dossier actions
└── pubspec.yaml                      # Packages: http, shared_preferences, youtube_player_flutter / url_launcher, confetti, lucide_icons_flutter, share_plus, etc.
```

---

## 4. Shared Backend API Compatibility (`server/`)

No backend rewrites are required (`server/src/app.js` already permits requests with no `Origin` header from native mobile clients):

- **Health**: `GET /api/health`
- **Auth & OTP**: `POST /api/auth/register`, `POST /api/auth/login`, `POST /api/auth/send-otp`, `POST /api/auth/verify-otp`, `POST /api/auth/reset-password`, `GET /api/auth/me`
- **Catalog**: `GET /api/careers`, `GET /api/careers/categories`, `GET /api/careers/:id`, `GET /api/resources`
- **Assessment**: `POST /api/assessment/calculate`, `GET /api/assessment/history/:userId`
- **AI Advisor**: `POST /api/ai/chat`, `GET /api/ai/suggested-questions`
- **User Workspace Sync**: `POST /api/users/sync-profile`, `GET /api/users/profile/:userId`, `POST /api/users/save-career`, `GET /api/users/saved-careers/:userId`

---

## 5. Next-Step Execution Plan (After Confirmation)

1. **Data Sync Automation**: Run `mobile/scripts/sync_data_to_assets.mjs` so the Flutter app embeds the latest 82 careers, verified YouTube video links, 36 traits, and 41 degrees directly from `client/src/data/`.
2. **Initialize Flutter Android Project**: Run `flutter create --org com.clearpath.app --project-name clearpath_mobile mobile` cleanly inside `mobile/` with Android package ID, `INTERNET` permission, ClearPath adaptive app icon, and screen styling.
3. **Implement Core Services & Scoring Engine**: Port API client, session persistence, offline domain-gated assessment math, clean AI message parser, and dynamic career prompt builder.
4. **Build Mobile-First UI Screens**: Implement smooth 60/120fps bottom-tab navigation, touch-friendly sliders, industry category carousels, in-app YouTube player + direct video links, interactive checklists, Notion workspace tabs, and Brevo OTP auth flows.
5. **Verify & Compile Shareable APK**:
   - Run `flutter analyze` and Dart unit tests for the scoring engine & dynamic advisor prompts.
   - Build release APK cleanly using Android Studio's JBR (`flutter build apk --release`) -> **`mobile/build/app/outputs/flutter-apk/app-release.apk`**, ready to install directly on any Android phone and share via WhatsApp/Drive/USB!
