# Picora

**Picora** is a calm, curated Android photo gallery and organizer built with **Flutter**, **Dart**, **Riverpod**, and **Clean Architecture**.

## Features

- **Curated Gallery Timeline** — Photos grouped by timeline (`Today`, `Yesterday`, `This Week`, month/year), with quick filters (`All`, `Favorites`, `Recent`, `Imported`) and device photo import via `image_picker`.
- **Full-Screen Photo Viewer** — Swipeable `PageView` with `InteractiveViewer` pinch-to-zoom, toggleable overlays, favorite toggle, delete with undo, and bottom sheets for albums, tags, and editable metadata.
- **Albums & Smart Collections** — Built-in `Favorites` and `All Photos` smart tiles, user-created albums with mosaic cover previews, album rename/delete (with cascading cleanup), and multi-select photo curation.
- **Search & Tag Discovery** — Live search across titles, locations, notes, tags, and album names, paired with a tag frequency browser and favorites-only filtering.
- **Personalization & Persistence** — System / Light / Dark Material 3 appearance ("Warm Editorial Studio" palette), configurable grid density (`2 / 3 / 4` columns), caption toggle, library stats, and sample library reset — persisted locally with `shared_preferences`.

## Architecture

Picora follows a **feature-first Clean Architecture** layout:

```text
lib/
├── main.dart                         # ProviderScope bootstrap & SharedPreferences initialization
├── app/
│   ├── app.dart                      # MaterialApp.router root & theme wiring
│   ├── app_shell.dart                # Persistent bottom NavigationBar shell
│   ├── providers/app_providers.dart  # Centralized DI & Riverpod provider graph
│   └── router/                       # GoRouter routes & path helpers
├── core/
│   ├── constants/                    # App constants & centralized UI strings
│   ├── errors/                       # Sealed Failure hierarchy
│   ├── theme/                        # Color tokens, spacing, typography, light/dark themes
│   ├── utils/                        # Result<T>, DateFormatter, Validators
│   └── widgets/                      # Reusable shared UI components
└── features/
    ├── gallery/
    │   ├── domain/                   # PhotoItem entity, repository contract, use cases
    │   ├── data/                     # PhotoItemModel, SeedCatalog, local datasource, repo impl
    │   └── presentation/             # GalleryController, GalleryScreen, PhotoViewerScreen, sheets
    ├── albums/
    │   ├── domain/                   # Album entity, repository contract, use cases
    │   ├── data/                     # AlbumModel, local datasource, repo impl
    │   └── presentation/             # AlbumsController, AlbumsScreen, AlbumDetailScreen, widgets
    ├── search/
    │   └── presentation/             # SearchController, derived searchResultsProvider, SearchScreen
    └── settings/
        ├── data/                     # PicoraSettings & SettingsRepository
        └── presentation/             # SettingsController & SettingsScreen
```

## Key Packages

- `flutter_riverpod` — scalable, testable state management (`Notifier` / `AsyncNotifier`)
- `go_router` — declarative navigation with `StatefulShellRoute.indexedStack`
- `shared_preferences` — local metadata, album, and preference persistence
- `image_picker` — importing real photos from the Android device gallery
- `intl` — timeline and date formatting

## Getting Started

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

To run on a connected Android device or emulator:

```bash
flutter run
```

## Project Independence

Picora lives in its own standalone directory (`picora/`) with package ID `com.picora.picora` and does not modify or depend on any other project in this workspace.
