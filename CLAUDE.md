# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Sari Scan is a Flutter **Android-only** app for sari-sari stores (small retail shops in the Philippines). It does two things: barcode-based price lookup, and a customer credit ledger ("Mga Utang").

**Current Status:** Both features implemented — scan/register/manage products, and per-customer utang ledger with Trash.

**Planned Features:**
- Export and import functionality for backup and restore
- Standalone static website for managing products (uses import/export files, no backend)

**Limitations:** Price lookup relies on barcodes; products without one (e.g., eggs, onions, garlic) are saved with an empty barcode and found by name in the Products list.

## Commands

```bash
# Install dependencies
flutter pub get

# Generate code (required after modifying database schema in lib/database.dart)
dart run build_runner build

# Watch for changes and regenerate code automatically
dart run build_runner watch

# Run on connected device/emulator
flutter run

# Build signed release artifacts (see Release Signing below)
flutter build apk --release
flutter build appbundle --release

# Run tests
flutter test

# Run a single test file
flutter test test/db_test.dart

# Static analysis
flutter analyze

# Format code
dart format lib/
```

## Release Signing

Release builds are signed with the upload key, not the debug key. `android/app/build.gradle.kts` loads `android/key.properties` and wires it to the `release` build type, following the [Flutter Android deployment guide](https://docs.flutter.dev/deployment/android#sign-the-app).

Both `key.properties` and the keystore it names are gitignored, so **a fresh clone cannot build release variants**. Without `key.properties`, Gradle fails at *configuration* time — before any task runs, so even `flutter run` breaks. That is deliberate: it makes a silently debug-signed release impossible, at the cost of needing the secret present for any release build (including in CI).

`storeFile` is a path relative to the `:app` module directory (`android/app/`), so the keystore at `android/upload-keystore.jks` is referenced as `../upload-keystore.jks`. Prefer a relative path — an absolute one goes stale if the project directory moves.

## Google Play Uploads

`fastlane` (`brew install fastlane`) uploads to the Play Console. Run it from the repo root:

- `fastlane check` — build the bundle and validate it with Google Play, changing nothing
- `fastlane draft` — build and upload the bundle and release notes as a draft production release
- `fastlane screenshots` — retake all 17 store screenshots in about 3 minutes, uploading nothing
- `fastlane listing validate_only:true` — validate the store text, icon, feature graphic and screenshots, changing nothing
- `fastlane listing` — upload them and **send them for review at once**. Google rejects holding them back, so they go live once approved unless Managed publishing is on in the Play Console

A draft reaches nobody until it is released in the Play Console. Release notes are in `fastlane/metadata/android/en-GB/changelogs/<build number>.txt`, 500 characters at most; add one for every build number.

`fastlane screenshots` runs the app with made-up data (`fastlane/screenshots/demo_app.dart`) on a phone and two tablet emulators that it creates and deletes itself. It finds buttons by their English labels, so a renamed label needs the same change in `store_screenshots.rb`, where the captions, devices and steps are. It needs Google Chrome to draw the frames: `phone.html.erb` and `tablet.html.erb` are separate designs, and each has its own shots and captions. The emulators run hidden; set `SHOW_EMULATORS=1` to watch them. Look at the new images before uploading, and upload them with the release that has the same design.

The service account key is read from `~/.config/sari_scan/play-store-key.json`, or from the path in `SUPPLY_JSON_KEY`. It can publish to the store, so keep it out of this public repo.

## GitHub Actions

- `.github/workflows/test.yml` — analysis and tests, on every pull request and on `master`
- `.github/workflows/google-play.yml` — runs the tests, then `fastlane draft` when a tag such as `v1.4.0+10` is pushed, then publishes a GitHub release with the same notes. It can also be started by hand with `check` or `draft`. Releasing the draft stays a manual step

Do not run `fastlane draft` yourself for a version whose tag will do it: Google Play takes each build number only once.

The signing key, `key.properties` and the Play Store key are secrets of the `google-play` environment (`UPLOAD_KEYSTORE_BASE64`, `KEY_PROPERTIES`, `PLAY_STORE_KEY`), which only `master` and `v*` tags may use. Actions are pinned to a commit because they run beside those secrets. CI uses the Flutter version in `.fvmrc` and the fastlane version in `Gemfile.lock`; change `.fvmrc` when you upgrade Flutter.

## Architecture

**No state management library** — uses StatefulWidget with setState directly. No dependency injection or repository pattern.

### Data Flow
Pages call database functions directly from `lib/db.dart`. The database layer exposes top-level async functions that use a singleton Drift database instance. Pages reload their data after navigation. `HomePage` keeps both tabs alive in an `IndexedStack`, so it bumps the shown tab's `refreshToken` to make it reload on a tab change and after scanning.

`lib/db.dart` exposes:
- Products: `queryProducts()`, `insertProduct()`, `updateProduct()`, `deleteProduct()`
- Customers: `queryCustomers({trashed})`, `getCustomer()`, `insertCustomer()`, `updateCustomer()`, `deleteCustomer()`, `setCustomerTrashed()`, `purgeExpiredTrash()`
- Entries: `queryEntries()`, `insertEntry()`, `updateEntry()`, `deleteEntry()`, `restoreEntry()`
- Tests: `setDatabaseForTesting()` / `resetDatabaseForTesting()` to inject an in-memory executor

`queryCustomers()` computes each balance in SQL with a left join and filtered sums, so the list view does not need to load every entry. `_queryOwingSince()` does the same for when each debt began; `test/large_data_test.dart` checks that it agrees with `currentEntryCount()`.

The database runs in a background isolate so that large queries do not freeze the screen. Lists build rows lazily (`ListView.builder` or slivers); do not build one widget per record up front.

### Key Files
- `lib/main.dart` — App entry point, MaterialApp with Material 3, theme and locale management, startup trash purge
- `lib/models.dart` — `Product`, `Customer`, `UtangEntry`, `CustomerWithBalance`, `UtangType` enum, plus pure `balanceOf()`, `totalOutstanding()` and `roundToCentavos()`
- `lib/database.dart` — Drift table definitions and migration strategy
- `lib/database.g.dart` — Generated Drift code (do not edit manually)
- `lib/db.dart` — Database API layer exposing top-level functions; uses singleton Drift database
- `lib/core/currency.dart` — Philippine Peso formatter (`phpFormat`)
- `lib/core/brand_theme.dart` — `BrandTheme.light` / `.dark`: all colors and shared component styling
- `lib/core/crimped_border.dart` — `CrimpedBorder`, the zigzag snack-pack edge used by app bars and panels
- `lib/core/date_format.dart` — Locale-aware `entryDateFormat()` / `entryTimeFormat()` for ledger entries
- `lib/core/motion.dart` — `Motion`, the shared animation durations and curve
- `lib/core/trash.dart` — `trashRetention` (30 days) and pure `daysUntilPurge()`
- `lib/l10n/` — Internationalization; English uses "Debts", "Debt" and "Payment" where Cebuano uses Mga Utang, utang and bayad; edit `app_en.arb` / `app_ceb.arb`, the `.dart` files are generated
- `lib/core/amount.dart` — `parseAmount()`, `maxAmount` and friends, shared by price and utang fields
- `lib/core/search.dart` — `searchItems()`, the in-memory search behind both lists
- `lib/core/feedback.dart` — `showMessage()` (snackbar with optional Undo), `trySave()`, `runUndo()`
- `lib/core/screen_size.dart` — `hasRoomForTwoColumns()`, true on tablets but not on phones held sideways
- `lib/core/scan_picker.dart` — `pickBarcode()`, which barcode in view the user means
- `lib/core/running_total.dart` — `RunningTotal`, items added up while scanning; in memory only
- `lib/core/phone_settings.dart` — `openPhoneSettings()`, a method channel handled in `MainActivity.kt`
- `lib/pages/quantity_sheet.dart` — Asks how many of a product, for a typed count
- `lib/pages/running_total_sheet.dart` — The running total, which can be saved as an utang
- `lib/pages/home_page.dart` — Tab shell: Products, Scan, Mga Utang. Opens on Products so debts are not on show at the counter
- `lib/pages/camera_page.dart` — Barcode scanning via `mobile_scanner`
- `lib/pages/settings_page.dart` — Theme and language pickers
- `lib/pages/product_management/`
  - `products_page.dart` — Product list with search and sort
  - `product_sheet.dart` — Bottom sheet to add, edit or delete a product
- `lib/pages/mga_utang/` — Customer credit ledger
  - `mga_utang_page.dart` — Customer list with search, sort, total, and quick add utang on each row
  - `customer_ledger_page.dart` — One customer's balance and entries; tap an entry to correct it
  - `edit_customer_page.dart` — Add or edit a customer (name, optional phone)
  - `add_entry_sheet.dart` — Bottom sheet for recording or correcting utang or bayad
  - `pick_customer_sheet.dart` — Asks whose utang a running total is
  - `trash_page.dart` — Trashed customers
- `lib/components/` — Reusable UI components
  - `change_highlight.dart`, `changing_figure.dart`, `reveal.dart`, `delayed_spinner.dart` — Shared motion
  - `running_total_bar.dart` — The total along the bottom of the scan page
  - `quantity_stepper.dart` — Minus, count and plus on the scan result card; tap the count to type it
  - `back_to_top_button.dart` — Shown on Products and Mga Utang once more than a screen has been scrolled past
  - `brand/` — `RecordRow` (every list row), `ThumbBar`, `PriceTag`, `ScanBrackets`, `EmptyState`

### Mga Utang (customer credit ledger)
Customers buy on credit and pay later. Each customer has a ledger of entries, each either a debt (`UtangType.debt`, "utang") or a payment (`UtangType.payment`, "bayad").

- Balance is derived, never stored. `balanceOf()` in `lib/models.dart` is the single pure implementation; `queryCustomers()` mirrors the same arithmetic in SQL for list views.
- Peso amounts round to whole centavos via `roundToCentavos()` so a settled balance compares equal to zero instead of leaving floating-point residue.
- A new bayad starts at the full balance, since most customers settle in one go. Typing replaces it for a partial payment.
- The ledger folds away entries from before the last settled balance (`currentEntryCount()`); `CustomerWithBalance.owingSince` drives the "Oldest utang" sort.
- `totalOutstanding()` sums only positive balances — an overpaid customer does not reduce the store total.

### Tablets
- With room for two columns, `MgaUtangPage` shows the ledger beside the list (`CustomerLedgerPage.beside`), and Products has two columns. `LedgerPane` keeps the two sides in step: a change on either one reloads the other.
- On a wide, short screen the scan result card is at the side, so the camera keeps its height.
- The default screen in widget tests counts as a tablet. Call `usePhoneScreen()` from `test/phone_screen.dart` to test the phone layout.

### Trash (soft delete)
Customers are soft-deleted, not removed. `Customers.deletedAt` is the flag.

- Trashed customers are view-only and show a "deletes in N days" countdown from `daysUntilPurge()`.
- Retention is 30 days (`trashRetention`).
- There is no scheduler or backend, so `purgeExpiredTrash()` runs on app startup and when the Trash page opens.
- Only trashed customers can be permanently deleted; active ones must be trashed first.

### Theme and Locale Management
Theme mode (system/light/dark) and locale (English/Cebuano) are held in `MyApp` state, persisted via `shared_preferences`, and exposed to the tree through an `InheritedWidget` (`_AppSettingsScope`). Pages access them through static methods:
- `MyApp.setThemeMode(context, mode)` and `MyApp.themeMode(context)`
- `MyApp.setLocale(context, locale)` and `MyApp.locale(context)`
- Getters watch the scope so dependents rebuild; setters read it without subscribing.
- Localized strings are accessed via `AppLocalizations.of(context)`

Cebuano has no Flutter-bundled Material or Cupertino localizations, so `main.dart` registers `_CebuanoMaterialLocalizationsDelegate` and `_CebuanoCupertinoLocalizationsDelegate` that fall back to English. `lib/core/date_format.dart` does the same for `intl` date patterns — it checks `DateFormat.localeExists` and falls back rather than throwing.

### Brand and styling
The look comes from snack packs: coffee brown, soft crimped edges and a gold accent.

The app icon is a snack pack whose barcode is also a shop window (wide bar) and door (long bar). Edit the SVGs in `assets/`, export each to the PNG beside it (`icon.png` at 512px, the others at 1024px), then run `dart run flutter_launcher_icons`. Copy shape or color changes to `res/drawable/splash_logo.xml` too. The launcher background is white because Android shows black behind a transparent icon.

- Style shared components in `BrandTheme`, not per page. Pages should not set their own corner radius, button size, or input border.
- Read colors from `ColorScheme` roles: `tertiaryContainer` is gold for prices and the main action, `primary` is coffee brown for the brand and plain controls, `secondary` is blue for payment (bayad) and settled, `error` is brick red for debt (utang) or delete.
- Crimped edges belong on headers, bottom bars and the scan result card, not on rows, forms or sheets.
- Reversible actions happen at once and offer Undo. Only permanent customer deletion asks first.
- A failed save keeps the form open with what was typed. Forms use `DiscardGuard`, and sheets cannot be dragged closed because that would skip it.
- `test/brand_theme_test.dart` checks that text color pairs meet 4.5:1 contrast in both themes. Add new pairs there.

### Motion
Motion shows what changed and never delays a tap. Take durations and the curve from `lib/core/motion.dart`, and use `Motion.of()` or `Motion.isOff()` so nothing moves when the phone has animations turned off.

- Amounts never count up or cross-fade, because a half-way figure looks like a real one. `ChangingFigure` shows the new amount in full from the first frame.
- `ChangeHighlight` tints the one row that a reload added or changed, on Products, Mga Utang and the ledger.
- Nothing may move under a finger. `RunningTotalBar` is on the scan page even while empty, so the first item does not push the result card up, and the customer picker fills its sheet, so that a quick second tap cannot hit something else.
- A customer row grows into its ledger with `OpenContainer` from the `animations` package. It has no back gesture preview, always fills the screen, and leaves a blank row if it closes without animating, so use it only from a list row to a full page, and never with animations off. Look up current data in `closedBuilder`, which is kept from when the page opened.
- Import `material_ui` and `cupertino_ui`, never `flutter/material.dart` or `flutter/cupertino.dart`, which are deprecated. `animations` 3.x needs `material_ui`.
- No looping animations: they repaint constantly and hang `pumpAndSettle` in tests.

### Navigation
Imperative navigation with `Navigator.push()`. No named routes.

### Barcode Scanning Flow
1. `CameraPage` loads all products into a map by barcode, and shows "not in your list" only once that has succeeded
2. A barcode is read anywhere on screen; the brackets are only a guide. `pickBarcode()` keeps the current barcode while it is in view, otherwise takes the one nearest the center
3. The result card stays until another barcode is scanned or it is closed
4. Adding or editing opens `ProductForm` in a sheet with the camera stopped; saving goes back to scanning
5. On return from the background the camera restarts only if the app was really hidden, so the permission prompt cannot loop

To test scanning on the emulator, set a barcode PNG with `adb emu virtualscene-image wall <png>` and play the `Walk_to_image_room` macro with `adb emu automation play`.

### Database Schema
Uses **Drift** for type-safe database operations. SQLite database `sari_scan.db`, **schema version 3**:

```dart
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get price => real()();
  TextColumn get barcode => text()();
}

class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class UtangEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId => integer().references(Customers, #id)();
  TextColumn get type => textEnum<UtangType>()();
  RealColumn get amount => real()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
```

**Migration history:**
- v1 → v2: added `Customers` and `UtangEntries`
- v2 → v3: renamed `archived_at` to `deleted_at` when Archive became Trash

After modifying the schema in `lib/database.dart`, run `dart run build_runner build` to regenerate `lib/database.g.dart`, bump `schemaVersion`, add an `onUpgrade` branch, and cover it in `test/migration_test.dart`.

### Currency
Uses `intl` package — `phpFormat` global in `lib/core/currency.dart` for Philippine Peso (₱) formatting.

## Testing

Tests live in `test/` and run against an in-memory database injected with `setDatabaseForTesting()`. Pure logic (`balanceOf`, `roundToCentavos`, `daysUntilPurge`, date formats) is tested directly without a database. `test/migration_test.dart` uses `sqlite3` to verify schema upgrades against real old-version databases.
