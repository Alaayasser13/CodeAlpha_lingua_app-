# Lingua – Language Learning App (Flutter)

## Run it
1. `flutter create lingua_app` then replace its `lib/` folder and `pubspec.yaml` with these files
   (or run `flutter create .` inside this folder to generate the platform folders).
2. `flutter pub get`
3. `flutter run`

## Structure
- `lib/data.dart` – local languages, vocabulary, phrases, sentences, lessons
- `lib/store.dart` – state + local saving (shared_preferences)
- `lib/widgets.dart` – theme colors, reusable cards, buttons, text-to-speech
- `lib/*_screen.dart` – Home, Language, Study (flashcards + lessons), Quiz, Progress

Pronunciation uses the device's built-in text-to-speech (flutter_tts), so no API is needed.
