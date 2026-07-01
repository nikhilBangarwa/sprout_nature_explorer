# Nature Explorer

A preschool-friendly Flutter learning app with two adventures:

1. **Balloon Pop Adventure** (Task 2) — pop balloons, collect stars, complete the challenge.
2. **Nature Hunt Adventure** (Task 4) — use the device camera and on-device AI to find real flowers.

## Project structure

```
lib/
├── main.dart                          # App entry point
├── app/
│   └── nature_explorer_app.dart       # Root MaterialApp
├── core/
│   ├── theme/
│   │   └── app_theme.dart             # Shared colors & typography
│   └── widgets/
│       ├── activity_card.dart         # Home screen activity cards
│       └── gradient_scaffold.dart     # Shared gradient background
└── features/
    ├── home/
    │   └── presentation/
    │       └── home_screen.dart       # Nature Explorer home
    ├── balloon_pop/
    │   ├── presentation/
    │   │   └── balloon_pop_screen.dart
    │   └── services/
    │       └── balloon_audio_service.dart
    └── nature_hunt/
        ├── domain/
        │   └── nature_label_matcher.dart
        ├── services/
        │   ├── camera_capture_service.dart
        │   └── nature_label_service.dart
        └── presentation/
            ├── nature_hunt_screen.dart
            └── widgets/
                ├── hunt_progress_card.dart
                ├── hunt_completion_overlay.dart
                └── nature_star_burst.dart
```

## Setup instructions

### Prerequisites

- Flutter SDK 3.11+ (tested on 3.41.6)
- Android Studio or VS Code with Flutter extensions
- A physical Android device **or** emulator with a camera (for Nature Hunt)

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Audio assets (Balloon Pop)

Balloon pop sounds live in `assets/audio/`. If missing, regenerate placeholders:

```bash
python tools/generate_audio.py
```

### 3. Android permissions

Camera permission is declared in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.CAMERA"/>
```

The app requests permission at runtime when Nature Hunt starts.

### 4. Run on Android

```bash
flutter run
```

**Emulator tip:** Use an AVD with a virtual camera (Extended Controls → Camera → Webcam or Virtual scene).

**Device tip:** Grant camera permission when prompted. Point the camera at real flowers for best ML Kit results.

### 5. Run tests

```bash
flutter test
flutter analyze
```

## Nature Hunt — how it works

1. Tap **Nature Hunt Adventure** on the home screen.
2. Allow camera access when prompted.
3. Point the camera at a flower and tap **Capture Flower**.
4. ML Kit analyzes the photo on-device and detects nature labels (Flower, Plant, Tree, Leaf).
5. When a **Flower** is recognized, progress advances: Flower 1/5 → 5/5.
6. At 5/5: stars, confetti, trophy animation, and a challenge-complete screen appear.

All image labeling runs **on-device** via `google_mlkit_image_labeling` — no cloud API key required.

## Dependencies

| Package | Purpose |
|---------|---------|
| `audioplayers` | Balloon pop sound effects |
| `confetti` | Celebration animations |
| `camera` | Camera preview and capture |
| `google_mlkit_image_labeling` | On-device object recognition |
| `permission_handler` | Runtime camera permission |

## Navigation

```
Home Screen
 ├── Balloon Pop Adventure  (unchanged Task 2 gameplay)
 └── Nature Hunt Adventure  (Task 4 camera + AI hunt)
```

Use the system back button or the back arrow to return to the home screen from either activity.
