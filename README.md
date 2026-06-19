# 🤖 AI Story Buddy & Quiz

A delightful Flutter application that combines storytelling, text-to-speech narration, animations, and interactive quizzes to create an engaging learning experience for children.

## ✨ Features

### 📖 Interactive Story Experience

* Beautiful story card UI
* Child-friendly design
* Animated AI Buddy character
* Smooth transitions and micro-interactions

### 🎧 Text-to-Speech Narration

* Read stories aloud using Flutter TTS
* Narration status indicators
* Loading and speaking states
* Error handling and retry support

### 🧠 Dynamic Quiz System

* Quiz generated from JSON data
* Automatic quiz display after narration
* Flexible option rendering
* Easily scalable for multiple stories

### 🎉 Interactive Feedback

* Confetti celebration for correct answers
* Shake animation for incorrect answers
* Haptic/vibration feedback
* Success animations

### ⚡ Performance Optimized

* Provider state management
* Optimized widget rebuilds
* Smooth animations
* Responsive UI

---

## 🏗️ Architecture

```text
lib/
├── main.dart
├── models/
│   └── quiz_model.dart
├── providers/
│   └── story_provider.dart
├── services/
│   └── tts_service.dart
├── screens/
│   └── home_screen.dart
└── widgets/
    ├── ai_buddy_widget.dart
    ├── story_card.dart
    ├── quiz_card.dart
    └── success_widget.dart
```

---

## 🛠️ Tech Stack

* Flutter
* Dart
* Provider
* Flutter TTS
* Confetti
* Lottie
* Flutter Animate
* Vibration

---

## 📱 Story Flow

1. User opens the app.
2. AI Buddy welcomes the user.
3. User taps "Read Me A Story".
4. Story is narrated using Text-to-Speech.
5. Quiz automatically appears.
6. User answers the question.
7. Correct answer triggers celebration.
8. Incorrect answer triggers feedback animation.

---

## 📊 State Management

Implemented using Provider.

States:

* Idle
* Loading
* Speaking
* Quiz Visible
* Success
* Error

---

## 🎯 Design Decisions

### Why Flutter?

Flutter provides a single codebase, excellent animation support, fast development, and consistent UI across platforms.

### Why Provider?

Provider offers lightweight and scalable state management while maintaining code readability.

### Why JSON-driven Quiz?

The quiz UI is generated dynamically from data, making the application scalable and maintainable.

---

## 🚀 Getting Started

```bash
git clone <repository-url>
cd pablo_story_buddy
flutter pub get
flutter run
```

---

## 👨‍💻 Developer

Rohit

Flutter Developer

Built as part of the Peblo Mobile App Developer Challenge.
