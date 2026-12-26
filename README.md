# PICORA – Culture & Heritage

| Field | Value |
| --- | --- |
| **Application ID** | `com.picora.picora` |
| **Application Name** | **PICORA – Culture & Heritage** |
| **Version** | `1.0.0+1` (`AppConstants.appVersion`: `2.0.0`) |
| **Platform** | Android (Release APK ready) & Web |
| **Theme** | Premium Royal Blue & White (Light / Dark / System Material 3) |
| **Languages** | English (`en`), Tamil (`ta` / தமிழ்), Hindi (`hi` / हिन्दी) |
| **Backend Mode** | 100% Offline-First (Local `SharedPreferences` — No Firebase) |

## Description

**PICORA – Culture & Heritage** is a modern, educational mobile application designed to preserve, showcase, and teach cultural traditions, classical arts, festivals, textiles, paintings, sculptures, handicrafts, and historic architecture through **12 genuine, high-resolution museum and Wikimedia Commons archival photographs**.

Every exhibit includes structured educational information — **Origin**, **Historical Period / Era**, **Historical Background**, **Traditions & Practice**, **Cultural Significance**, and **Key Heritage Highlights** — wrapped in a calm, responsive royal blue-and-white interface with smooth lightweight animations, global multilingual search, persistent study bookmarks, and secure local authentication.

## Five Main Pages

1. **Home** — Personalized greeting, `PICORA – Culture & Heritage` header, global search trigger, live notification bell badge, 8 cultural category filters, Featured Heritage carousel, Traditional Art Highlights strip, and Educational Reading & Exhibits masonry grid.
2. **Explore** — Discover cultural works across **Dance, Music, Festivals, Clothing, Paintings, Sculptures, Handicrafts, and Architecture** with live search, tradition/era tags, sorting, and rich detail pages.
3. **Culture Gallery** — Dedicated exhibition gallery featuring numbered archival plates (`PLATE 01`–`PLATE 12`), **Cards / Plates** layout toggle, category filtering, full-screen image inspection, bookmarking with Undo, and inline historical/significance notes.
4. **Saved** — Personal study bookmarks and custom collections with persistent save/unsave (isolated per user account), category filtering, Undo snackbar, Clear All confirmation, and empty-state guidance.
5. **Profile** — Logged-in user identity, avatar upload/camera picker, editable personal information, Saved Places & archive stats, Language Preferences (`EN / TA / HI`), Settings access (Privacy, Theme, Notifications, Help & FAQ), and confirmed Logout.

## Tech Stack Used

| Layer | Technology / Package | Purpose |
| --- | --- | --- |
| **Framework & Language** | **Flutter `3.50.4`** / **Dart `3.14.4`** | Cross-platform Android & Web UI |
| **UI & Design System** | `material_ui: ^1.1.0`, `cupertino_icons: ^1.0.8` | Material 3 theming, Light/Dark/System palettes, custom duotone vector icons (`PicoraNavIcon`), bespoke `PicoraLogo` |
| **State Management** | `provider: ^6.1.5+1` (`ChangeNotifier`) | Centralized reactive state (`PicoraController`) |
| **Local Persistence** | `shared_preferences: ^2.5.6` | Offline-first storage for accounts, sessions, profiles, bookmarks, collections, notifications, recent searches, theme, language, and privacy preferences |
| **Security / Auth** | `crypto: ^3.0.8` | Per-user salted **SHA-256** password hashing & offline session management (`LocalAuthService`) — **no Firebase** |
| **Grid Layout** | `flutter_staggered_grid_view: ^0.7.0` | Responsive multi-column masonry gallery grid |
| **Media Import** | `image_picker: ^1.2.4` | Importing custom profile avatars & user heritage photos from gallery or camera |
| **Localization** | `flutter_localizations`, `intl: ^0.20.3` | Full offline UI translation & date formatting for English, Tamil, and Hindi |
| **Identifiers** | `uuid: ^4.6.0` | Unique IDs for accounts, user photos, and collections |
| **Android Build** | Gradle (AGP), Java / Kotlin **17**, Android SDK 35/36, NDK `28.2.13676358` | Release APK compilation & icon tree-shaking |
| **Testing** | `flutter_test`, `flutter_lints: ^6.0.0` | Unit, widget, responsive (`320×568`–`768×1024` + `1.25×` font scale), and 3-language QA suites (**44/44 passing**) |

## End Users

- **Students & Learners** studying Indian and South Asian art history, classical performing arts, ancient architecture, festivals, and traditional crafts in English, Tamil, or Hindi.
- **Educators & Researchers** looking for a clean, offline-ready visual reference archive with curated origins, eras, techniques, and cultural significance notes.
- **Culture & Heritage Enthusiasts** who want to browse authentic museum/archival photography, bookmark favorite exhibits, and organize personal study collections.
- **Android Mobile Users** across compact, standard, large, and tablet screen sizes — including users in low-connectivity environments thanks to bundled high-resolution assets and offline-first persistence.

## Technical Flow

```mermaid
flowchart TD
    A["App Startup (main.dart)"] --> B["Global Error Boundary + PicoraStorage Init"]
    B --> C["PicoraController Hydrates State from SharedPreferences"]
    C --> D["Splash Screen (Animated PicoraLogo)"]
    D --> E{"Active Session?"}
    E -- "No" --> F["Login / Sign Up (LocalAuthService: Salted SHA-256)"]
    F --> G["Save Session + Load Per-User Profile & Bookmarks"]
    G --> H{"Onboarding Done?"}
    E -- "Yes" --> H
    H -- "No" --> I["3-Slide Cultural Onboarding"]
    I --> J["Main 5-Tab Shell (_PicoraShell)"]
    H -- "Yes" --> J
    J --> K1["Home"]
    J --> K2["Explore (8 Categories)"]
    J --> K3["Culture Gallery (12 Archival Plates)"]
    J --> K4["Saved (Bookmarks & Collections)"]
    J --> K5["Profile & Settings"]
    K1 --> L["Global Search / Notifications / Exhibit Detail / Full-Screen Viewer / Studio"]
    K2 --> L
    K3 --> L
    K4 --> L
    K5 --> M["Language Switch (EN / TA / HI) · Theme · Privacy · Logout"]
    M --> C
```

### Step-by-Step Runtime Flow

1. **Bootstrap & Error Safety (`lib/main.dart`)**: Registers `FlutterError.onError`, `PlatformDispatcher.instance.onError`, and `ErrorWidget.builder` (`PicoraErrorFallback`), initializes `PicoraStorage` (`SharedPreferences`), and boots `PicoraController`.
2. **State Hydration (`lib/state/picora_controller.dart`)**: Loads persisted auth accounts, active session, per-user profile, per-user favorite IDs, cultural exhibits (`SampleGalleryData`), albums, notifications, recent searches, theme mode, language code (`en` / `ta` / `hi`), and privacy preferences.
3. **Authentication & Session Isolation (`LocalAuthService`)**: Supports email/password signup and login with strict validation, password strength meter, duplicate-email blocking, salted SHA-256 password hashing, Remember Me, and account-scoped profile/bookmark isolation.
4. **Navigation Shell (`lib/app.dart`, `lib/core/router/app_router.dart`)**: Uses an `IndexedStack` wrapped in lightweight directional fade/slide transitions across the 5 main tabs (`Home`, `Explore`, `Culture Gallery`, `Saved`, `Profile`) plus centralized `PageRouteBuilder` transitions for `PlaceDetailScreen`, `PhotoDetailScreen`, `PhotoStudioScreen`, `GlobalSearchScreen`, `NotificationsScreen`, `AlbumDetailScreen`, and `SettingsScreen`.
5. **Cross-Language Search & Filtering (`GlobalSearchService`)**: Performs instant offline relevance-ranked matching across titles, origins, historical notes, eras, collections, and cross-language category names (`en`, `ta`, `hi`).
6. **Persistent Bookmarking & Media Handling**: Toggling any heart or bookmark icon updates `PicoraController`, syncs immediately to account-scoped `SharedPreferences` keys, and shows an Undo snackbar. Custom avatars and photos are encoded safely with inline error handling via `MediaImportService`.
7. **Responsive & Accessible Rendering**: Uses shared `AppSpacing` breakpoints (`isCompact`, `isTablet`, adaptive `gutter`, adaptive `gridColumns`) and `Wrap`/`Expanded` layouts verified from `320×568` to `768×1024` and `1.25×` text scaling with zero overflows.

## Project Structure

```text
Common-Template/Source-Code/
├── assets/images/                        # 12 unique authentic cultural heritage JPEGs
├── android/app/src/main/                 # AndroidManifest.xml (label, INTERNET permission)
├── lib/
│   ├── main.dart                         # Safe bootstrap & global error boundary
│   ├── app.dart                          # MaterialApp, localization, 5-tab shell
│   ├── state/picora_controller.dart      # Reactive state & persistence coordinator
│   ├── core/
│   │   ├── constants/app_constants.dart  # Branding, 8 cultural categories, presets
│   │   ├── localization/app_localizations.dart # Full EN / TA / HI translation catalog
│   │   ├── router/app_router.dart        # Smooth centralized page transitions
│   │   ├── theme/                        # Blue & white palettes, spacing, typography
│   │   ├── utils/                        # Date & text formatters
│   │   └── widgets/                      # Nav bar, icons, logo, motion, shimmer, error card
│   ├── data/
│   │   ├── models/                       # PhotoItem, AlbumCollection, AuthAccount, UserProfile, AppNotification
│   │   ├── repositories/                 # PicoraStorage & SampleGalleryData (12 exhibits)
│   │   └── services/                     # LocalAuthService, GlobalSearchService, MediaImportService
│   └── features/
│       ├── auth/                         # SplashScreen, LoginScreen, SignUpScreen
│       ├── onboarding/                   # 3-slide cultural onboarding
│       ├── home/                         # HomeScreen + carousel, highlights, masonry cards
│       ├── discover/                     # DiscoverScreen + PlaceDetailScreen (heritage guide)
│       ├── gallery/                      # CultureGalleryScreen (Cards / Plates viewer)
│       ├── saved/                        # SavedScreen (bookmarks & collections)
│       ├── albums/                       # AlbumsScreen & AlbumDetailScreen
│       ├── search/                       # GlobalSearchScreen
│       ├── notifications/                # NotificationsScreen
│       ├── photo_detail/                 # Full-screen pinch-to-zoom plate viewer
│       ├── studio/                       # Non-destructive archival tone editor
│       ├── create/                       # ImportPhotoSheet (gallery/camera + validation)
│       ├── profile/                      # ProfileScreen & Edit Profile sheet
│       └── settings/                     # SettingsScreen (Account, Language, Theme, Privacy, Help, Logout)
└── test/
    ├── widget_test.dart                  # Unit, auth, persistence, motion, error & UI flow tests
    ├── responsive_test.dart              # Multi-screen Android & 1.25× font scale tests
    └── qa_review_test.dart               # EN / TA / HI 5-page & Gallery QA tests
```

## Getting Started & Build

Run from `Common-Template/Source-Code/`:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

### Demo Account (Offline Seed)

- **Email:** `elena@picora.app`
- **Password:** `Picora2026`

### Generated Release APK

```text
Common-Template/Source-Code/build/app/outputs/flutter-apk/app-release.apk
```
*(Release APK size: `58.2 MB`, `flutter analyze`: 0 issues, `flutter test`: 44/44 passed.)*
