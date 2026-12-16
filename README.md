# Lingua – Language Learning App (Flutter)

## App Screenshots

### Login Screen
![Login Screen](l.jpeg)
### Home Screen
![Home Screen](langua.jpeg)
### firebase
![firebase](firebase.png)

## Run it
1. `flutter create lingua_app` then replace its `lib/` folder and `pubspec.yaml` with these files
   (or run `flutter create .` inside this folder to generate the platform folders).
2. `flutter pub get`
3. `flutter run`

## Structure

- "lib/data.dart" – Local languages, vocabulary, phrases, sentences, and lessons.
- "lib/store.dart" – State management, local storage using SharedPreferences, and cloud synchronization using Firebase Cloud Firestore.
- "lib/auth_screen.dart" – User registration, login, and password reset using Firebase Authentication.
- "lib/auth_gate.dart" – Authentication state management and user access control.
- "lib/widgets.dart" – Theme colors, reusable widgets, cards, buttons, and text-to-speech.
- "lib/home_screen.dart" – Main dashboard and learning categories.
- "lib/language_screen.dart" – Language selection.
- "lib/study_screens.dart" – Vocabulary, flashcards, and daily lessons.
- "lib/grammar_screen.dart" – Grammar explanations, examples, and practice.
- "lib/quiz_screen.dart" – Interactive quizzes and score tracking.
- "lib/progress_screen.dart" – Learning progress and quiz history.
- "lib/main.dart" – App entry point and Firebase initialization.

Firebase Services

- Firebase Authentication – User registration and login.
- Cloud Firestore – Cloud storage for user progress, learned words, completed lessons, and quiz results.

Pronunciation uses Flutter TTS for text-to-speech functionality.
Pronunciation uses the device's built-in text-to-speech (flutter_tts), so no API is needed.
