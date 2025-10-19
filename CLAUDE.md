# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

TimeKeeper is a Flutter application for Android that monitors and limits app usage time. It uses native Android services (Accessibility Service, Usage Stats, Overlay) to track which apps are running and automatically blocks them when time limits are exceeded.

**Note:** This is a Polish-language application with UI text in Polish.

## Development Commands

### Setup and Dependencies
```bash
# Install Flutter dependencies
flutter pub get

# Run the app on connected device/emulator
flutter run

# Run in debug mode with specific device
flutter run -d <device-id>

# Build APK for release
flutter build apk --release
```

### Testing and Analysis
```bash
# Run tests
flutter test

# Analyze Dart code for issues
flutter analyze

# Run specific test file
flutter test test/widget_test.dart
```

### Debugging
```bash
# View Flutter logs
flutter logs

# View Android logs filtered for this app
adb logcat | grep -E "TimeKeeper|AppMonitor|BlockOverlay|UsageStats"

# Clear app data and restart
flutter clean && flutter pub get && flutter run
```

## Architecture

### Flutter-Native Communication

The app uses **MethodChannel** (`com.timeKeeper.time_keeper/app_monitor`) for bidirectional communication between Flutter (Dart) and Android (Kotlin). All native calls go through this channel.

### Flutter Layer (Dart)

- **[lib/main.dart](lib/main.dart)** - App entry point, MaterialApp configuration
- **[lib/models/app_info.dart](lib/models/app_info.dart)** - Data model for apps with properties: packageName, appName, usageTimeInMinutes, limitInMinutes, isBlocked, iconData
- **[lib/services/app_monitor_service.dart](lib/services/app_monitor_service.dart)** - Service class that wraps all MethodChannel calls to native Android code. This is the single point of contact for native functionality.
- **[lib/screens/home_screen.dart](lib/screens/home_screen.dart)** - Main UI screen displaying app list, usage stats, and limit management

### Android Native Layer (Kotlin)

Located in `android/app/src/main/kotlin/com/timeKeeper/time_keeper/`:

- **MainActivity.kt** - Handles MethodChannel calls from Flutter, orchestrates native components
- **UsageStatsHelper.kt** - Interfaces with Android's UsageStatsManager API to retrieve daily app usage data
- **AppMonitorAccessibilityService.kt** - AccessibilityService that monitors which app is currently in foreground and triggers blocking when limits are exceeded
- **BlockOverlayService.kt** - Displays full-screen overlay to block apps that have exceeded their time limits

### Data Flow

1. **Permission Check Flow**: Flutter → MainActivity → Android Settings
2. **Usage Stats Flow**: Flutter → MainActivity → UsageStatsHelper → Android UsageStatsManager API
3. **Limit Setting Flow**: Flutter → MainActivity → SharedPreferences + AppMonitorAccessibilityService
4. **Blocking Flow**: AppMonitorAccessibilityService (monitors) → BlockOverlayService (displays overlay)

### Permissions Required

The app requires three critical Android permissions that must be manually granted by the user:

1. **Usage Stats Permission** - To read app usage statistics
2. **Accessibility Service** - To monitor the currently active app
3. **Display Over Other Apps** - To show the blocking overlay

All permission checks and requests are handled through `AppMonitorService` in Flutter.

## State Management

The app uses **SharedPreferences** (via `shared_preferences` package) for:
- Storing app time limits (persisted across app restarts)
- Native side also uses Android SharedPreferences to share limits with AccessibilityService

## Key Implementation Details

### How Blocking Works

1. AccessibilityService continuously monitors `TYPE_WINDOW_STATE_CHANGED` events
2. When user opens an app, service checks if it has a limit and if limit is exceeded
3. If exceeded, service starts BlockOverlayService which displays full-screen overlay
4. User must return to home screen to dismiss the block

### Time Limit Reset

- Usage statistics and limits reset daily at midnight (handled by Android UsageStatsManager)
- Current implementation only tracks "today's" usage

### Known Limitations

- Blocking is not 100% foolproof - technically savvy users can disable the Accessibility Service
- Android-only (iOS does not allow this level of system integration)
- Requires manual permission grants by user
- No historical data beyond current day

## Testing Notes

- Main test file: [test/widget_test.dart](test/widget_test.dart)
- Native code testing requires a physical device or emulator (minimum SDK 21, target SDK 33+)
- Accessibility Service testing must be done on actual device as emulators may not fully support it

## Common Development Patterns

### Adding New MethodChannel Methods

1. Add method definition in `AppMonitorService` (Flutter side)
2. Add corresponding handler in `MainActivity.kt` inside `setMethodCallHandler` switch statement
3. Implement the actual logic in appropriate helper class (UsageStatsHelper, etc.)

### Modifying App Limits Storage

App limits are stored in two places:
- Flutter: via SharedPreferences (`shared_preferences` package)
- Android: via SharedPreferences (accessed by MainActivity and AccessibilityService)

Both must be kept in sync. Use `setAppLimits()` method which handles both.
