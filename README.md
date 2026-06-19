# ColorFun Kids

A child-friendly Flutter coloring app. Children choose a picture, draw over it,
save their art, and earn persistent stars.

## Features

- Built-in WAV effects for taps, painting, saves, and rewards.
- A persisted sound preference, stars total, and saved-artwork list.
- Responsive category, coloring, settings, and personal-gallery screens.
- Local PNG saving that still works when the device photo-gallery permission is
  unavailable. On supported devices, the same image is also copied to the
  **ColorFun Kids** photo album.
- Image cache sizing, paint-sound throttling, repaint boundaries, and a capped
  export resolution to keep memory use smooth on tablets.

## Complete application structure and file guide

```text
assets/
  images/                         Source coloring pictures
  sounds/                         tap, paint, save, and reward WAV effects
lib/
  main.dart                        Starts the Flutter application
  app/color_fun_kids_app.dart      App theme and initial splash route
  core/
    navigation/fun_page_route.dart  Shared page transition
    sound/sound_service.dart        Sound playback and preference-aware mute logic
    storage/app_preferences.dart    SharedPreferences keys and persistence helpers
    theme/app_theme.dart            Shared child-friendly colors and widget theme
  features/
    splash/presentation/splash_screen.dart
                                  Timed welcome screen
    home/presentation/home_screen.dart
                                  Entry page, category previews, and star counter
    category/presentation/category_screen.dart
                                  Full category picker
    gallery/
      data/coloring_image_data_source.dart
                                  Local category and picture catalogue
      domain/coloring_category.dart, coloring_image.dart
                                  Immutable category and picture models
      presentation/gallery_screen.dart
                                  Picture picker
    coloring/
      data/artwork_save_service.dart
                                  PNG file saving, gallery copy, and star award
      domain/drawing_stroke.dart   Efficient drawing stroke model
      presentation/coloring_screen.dart
                                  Coloring editor and PNG capture
      presentation/widgets/brush_size_selector.dart
      presentation/widgets/color_palette.dart
      presentation/widgets/coloring_canvas.dart
      presentation/widgets/drawing_actions.dart
      presentation/widgets/drawing_painter.dart
                                  Editor controls and efficient canvas rendering
    rewards/domain/reward_result.dart
    rewards/presentation/reward_screen.dart
                                  Saved-art reward data and celebration page
    settings/presentation/settings_screen.dart
                                  Sound toggle and star reset page
    my_gallery/domain/saved_artwork.dart
    my_gallery/presentation/my_gallery_screen.dart
                                  Persisted saved-art model and gallery page
test/widget_test.dart              Preference and navigation smoke tests
android/                           Android runner; package: com.colorfunkids.app
ios/, web/, macos/, linux/, windows/
                                  Standard Flutter platform runners
```

Every hand-written application file is listed above with its responsibility.
Flutter-generated runner files remain in their standard platform folders and
should normally only be changed for platform configuration.

## Dependencies

| Package | Why it is used |
| --- | --- |
| `audioplayers` | Plays bundled sound effects. |
| `shared_preferences` | Stores settings, stars, and the saved-art index. |
| `path_provider` | Finds the app documents directory for PNG artwork. |
| `gal` | Optionally copies artwork to the device photo gallery. |

## Run and verify

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

To see connected targets before running, use `flutter devices`.

## Build an Android APK

```bash
flutter build apk --release
```

The universal release APK is written to
`build/app/outputs/flutter-apk/app-release.apk`.

For smaller Play Store-ready APKs per CPU architecture:

```bash
flutter build apk --release --split-per-abi
```

Before a Play Store release, replace the template debug signing configuration
in `android/app/build.gradle.kts` with your private upload-key configuration.
Never publish an APK signed with the debug key. You can also build the Play
Store app bundle with:

```bash
flutter build appbundle --release
```
