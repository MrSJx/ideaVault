# IdeaVault 💡

A minimal, voice-powered idea capture app built with Flutter.

**Tagline**: *Your voice, your ideas.*

---

## Features

- 🎙️ **Voice Dictation** — Tap the mic, speak your idea, done.
- 🗂️ **Idea Blocks** — Each idea saved with date & timestamp.
- ✅ **Completion Tracking** — Tap the circle to mark done; idea lights up in green.
- 🔍 **Filter Tabs** — View All / Pending / Done ideas.
- 🗑️ **Swipe to Delete** — Swipe left on any card to remove it.
- 💾 **Persistent Storage** — Ideas saved locally via SharedPreferences.

---

## Setup

### 1. Prerequisites
- Flutter SDK `>=3.0.0`
- Dart `>=3.0.0`
- Android Studio / Xcode (for device/emulator)

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Run the app
```bash
flutter run
```

> Make sure a device or emulator is connected.

---

## Project Structure

```
lib/
├── main.dart                   # App entry point & theme
├── models/
│   └── idea.dart               # Idea data model + JSON serialization
├── services/
│   └── storage_service.dart    # SharedPreferences persistence layer
├── screens/
│   ├── home_screen.dart        # Main idea list + filter tabs
│   └── dictate_screen.dart     # Voice dictation screen
└── widgets/
    └── idea_card.dart          # Individual idea card with completion toggle
```

---

## Permissions Required

| Permission | Platform | Why |
|---|---|---|
| `RECORD_AUDIO` | Android | Voice dictation |
| `Microphone` | iOS | Voice dictation |
| `INTERNET` | Android | Speech recognition (Google STT) |

For **iOS**, add the following to `ios/Runner/Info.plist`:
```xml
<key>NSSpeechRecognitionUsageDescription</key>
<string>IdeaVault needs speech recognition to capture your ideas by voice.</string>
<key>NSMicrophoneUsageDescription</key>
<string>IdeaVault needs microphone access to listen to your ideas.</string>
```

---

## Packages Used

| Package | Purpose |
|---|---|
| `speech_to_text` | On-device/cloud speech recognition |
| `shared_preferences` | Local key-value storage |
| `google_fonts` | DM Sans + DM Mono typography |
| `flutter_animate` | Card entrance animations |
| `permission_handler` | Runtime permission requests |
| `uuid` | Unique IDs per idea |
| `intl` | Date formatting |

---

## Design

- **Theme**: Dark (GitHub-style `#0D1117` base)
- **Accent**: Emerald green `#2ECC71`
- **Completed state**: Dark green background + strikethrough + lighter green text
- **Font**: DM Sans (body) + DM Mono (timestamps)
