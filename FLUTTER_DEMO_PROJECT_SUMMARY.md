# Flutter Demo Project Summary (`~/workspace/flutter_demo`)

## Project Overview
- **Root directory**: `~/workspace/flutter_demo`
- **Language / Framework**: Dart (Flutter)
- **SDK version**: `^3.6.2`
- **Dependencies**: `flutter`, `shared_preferences`, `flutter_test`, `flutter_lints`
- **Design**: Material 3 (`use-material-design: true`)
- **Built-in APKs**: `app-debug.apk`, `app-release.apk` at root

---

## 1. Entry Point & App Shell
**File**: `lib/main.dart:18-28`
- `void main()` → `runApp(const BootstrapApp())`
- `BootstrapApp` creates `MaterialApp(title: '浊世江湖·手册', ...)`
- `RootLoader` async loads all data via `AppData.load()`, then renders nested scopes:
  `AppDataScope > FavoritesScope > TitlesScope > CollectionScope > MaterialApp`
- Bottom navigation (`NavigationBar`) has destinations: Home, Compendium, Map, Guide

---

## 2. Data Layer & JSON Parsing (`app_data.dart`)
**File**: `lib/data/app_data.dart:1-948`
- Defines many model classes: `SiteMeta`, `Guide`, `IntroSection`, `IntroData`, `CharacterInfo`, `SkillEntry`, `Achievement`, `SearchEntry`, `Changelog`, `AvoidGuide`, `FormulaNote/Entry/File`, `TitleEntry`, `NeigongEntry`, `EquipmentEntry`, `CraftEntry`, `TalentEntry`, `DungeonDropEntry`, `ResourceType`, `MapEntry`, etc.
- Provides static helpers:
  - `_decode(String asset)` → reads `assets/data/$asset.json` via `rootBundle.loadString`
  - `_decodeList<T>(...)`
  - `_loadOr(errors, asset, load, fallback)` → graceful fallback on error
- Central `AppData` object aggregates all sections (`meta`, `intro`, `guides`, `characters`, `skills`, `achievements`, `entries`, `changelogs`, `avoidGuide`, `formulas`, `titles`, `neigong`, `equipment`, `crafts`, `talents`, `dungeonDrops`, `resourceTypes`, `mapEntries`, `dataErrors`, `filterOptions`)
- Every page obtains live state via `AppDataScope.of(context)`

---

## 3. Persistence Stores (SharedPreferences)
| File | Purpose |
|------|---------|
| `lib/data/favorites.dart:1-44` | `FavoritesStore`: manages a `Set<String>` of IDs under key `'favorites.v1'`. `toggle(id)` adds/removes, persists & notifies listeners. `FavoritesScope.of(context)` returns the store. |
| `lib/data/titles_store.dart:1-42` | `TitlesStore`: similar persistence for unlocked titles under key `'titles.unlocked.v1'`. |
| `lib/data/collection_store.dart:1-40` | `CollectionStore`: similar persistence for collected items under key `'collection.collected.v1'`. |

---

## 4. Theme & UI Constants
**File**: `lib/ui/theme.dart:1-29`
- Defines color constants: `primary`, `ink`, `sub`, `pageBg`, `cardBorder`, `chipBg`, `chipFg`, `achievementGold`
- Returns `ThemeData` with Material 3, seed color `primary`, scaffold background `pageBg`

**File**: `lib/ui/widgets.dart:1-632`
- Provides reusable widgets:
  - `ListCard`, `EntryCard`, `ChoiceChip`, `FormulaEntryCard`, `FavoriteButton`, `AnimatedDropdown`, `AnimatedDropdownState`, `_BackArrowPainter`
  - Handles taps, favorites toggling, dropdown menus with smooth animation

---

## 5. Page Components (Screens & Navigation)
| File | Purpose |
|------|---------|
| `lib/pages/home_page.dart:18-349` | **HomePage**: shows intro sync status ("数据已是最新"), bottom navigation bar, `IndexedStack` of initial children (`HomePage`, `CompendiumPage`, `MapPage`, `GuideDirectoryPage`). Handles data loading and error display. |
| `lib/pages/favorites_page.dart:1-389` | **FavoritesPage**: displays saved favorite IDs grouped by prefix (`guide`, `char`, `skill`, …). Uses `AnimatedDropdown` for category selection, `ListView.separated` for items, each row includes an IconButton to toggle save/uncollect. |
| `lib/pages/title_page.dart:1-292` | **TitlePage**: title/unlocked titles progress bar, search input (`TextField`), filters by name/description/query, shows count of unlocked vs total. |
| `lib/pages/map_page.dart:1-?` | **MapPage**: filters map entries by map name/type, location, query; expanded rows show map name, type, location, description, materials, effects. |
| `lib/pages/guide_pages.dart:56` | **GuideDetailPage**: renders guide title, summary, and body lines in a vertical list. |
| `lib/pages/original_search_page.dart:1-?` | **OriginalSearchPage**: search for `SearchEntry` objects; supports `initialQuery` to pre-fill task titles when clicking from favorites. |
| `lib/pages/game_intro_page.dart:1-?` | **GameIntroPage**: game introduction with collapsible table of contents sections. |
| `lib/pages/formula_page.dart:1-?` | **FormulaPage**: shows formula entries grouped by file (`pills` vs `recipes`); each entry can be expanded/collapsed, with toggle favorite button per entry. |
| `lib/pages/collection_page.dart:1-?` | **CollectionPage**: shows collected items with back arrow, each row has favorite button toggle. |
| `lib/pages/changelog_page.dart:1-?` | **ChangelogPage**: lists changelog entries; filter dropdown to select a specific version. |
| `lib/pages/achievements_page.dart:1-?` | **AchievementPage**: progress card (`_AchievementProgressCard`) + list of achievements from `data.achievements`. |
| `lib/pages/guide_directory_page.dart:1-?` | **GuideDirectoryPage**: sidebar‑style directory with icons for sections (avoid‑guide, original‑search, recipes, pills, changelog, enlightenment‑exchange, etc.). |
| `lib/pages/stub_page.dart:19` | **StubPage**: placeholder ("… 整理中") shown while other pages load. |
| `lib/pages/detail_pages.dart:1-?` | **Detail pages**: e.g., `CharacterDetailPage` – scaffold with app bar, character info, and skill list with favorite button. |

---

## 6. Assets & JSON Data
- All JSON data lives under `assets/data/` (e.g., `recipes.json`, `pills.json`, `characters.json`, `skills.json`, `achievements.json`, `titles.json`, `guides.json`, etc.).
- Loaded at runtime via `rootBundle.loadString('assets/data/$asset')` in `AppData.load()` and parsed into the model classes above.
- Used by every page to display and manipulate content.

---

## 7. Android Build Configuration
- `~/workspace/flutter_demo/android/` contains standard Flutter Android project files:
  - `build.gradle`, `settings.gradle`, `local.properties`, `gradle/`, `gradlew`, `gradlew.bat`
  - `key.properties`, `local.key-store` (keystore for release APK)
- APKs generated in `~/workspace/flutter_demo/`: `app-debug.apk`, `app-release.apk`

---

## 8. Tests (Sample)
- `test/dungeon_drops_test.dart`, `test/neigong_render_test.dart`, `test/lazy_loading_test.dart`

---

*Generated by reading source files directly in the workspace.*