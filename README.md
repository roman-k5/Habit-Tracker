# Habitly - Habit Tracker

A Flutter app to track daily habits, monitor progress with real-time statistics, and build consistency through streak tracking.

## ✨ Features

- **Dark & Light Theme**: Toggle between dark and light modes
- **Habit Tracking**: Add, edit, and delete daily habits
- **Weekly Statistics**: Real-time completion rates with color-coded progress bars
- **Streak Tracking**: Track consecutive days and automatic failure detection
- **Firebase Authentication**: Email-based user authentication
- **Cloud Sync**: All data syncs with Cloud Firestore
- **Bottom Navigation**: Home, Stats, and Profile screens
- **User Profile**: Manage account and privacy settings

## 🛠️ Tech Stack

- **Framework**: Flutter 3.10.4
- **Language**: Dart
- **Backend**: Firebase (Auth, Cloud Firestore)
- **State Management**: ValueNotifier
- **Packages**: http, path_provider, flutter_launcher_icons

## 📁 Project Structure

```
lib/
├── main.dart              # App entry point with theme system
├── homescreen.dart        # Habit tracking interface with bottom nav
├── stats_screen.dart      # Weekly stats and progress bars
├── profile.dart           # User profile and theme settings
├── login_screen.dart      # Email login
├── signup_screen.dart     # User registration
├── welcomescreen.dart     # Auth choice screen with logo
├── account_privacy.dart   # Account and privacy management
├── models/
│   └── habit_model.dart   # Habit data structure
└── services/
    └── firestore_service.dart  # Cloud Firestore operations
```

## 🎨 Design

**Dark Mode**: `#0A0E27` background, `#1A1F3A` cards, green accent `#00C853`
**Light Mode**: White background, light gray cards, green accent `#00C853`

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10.4+
- Firebase project configured
- Android/iOS emulator or device

### Installation

```bash
git clone https://github.com/roman-k5/Habit-Tracker-.git
cd habit_tracker
flutter pub get
flutter run
```

### Firebase Setup
1. Create Firebase project
2. Add `google-services.json` (Android) to `android/app/`
3. Add `GoogleService-Info.plist` (iOS) to `ios/Runner/`

## 📱 How to Use

- **Home Screen**: Add habits, check them off daily
- **Stats Screen**: View weekly completion rates and progress
- **Profile**: Toggle dark/light mode, manage account

## 🔄 Real-Time Features

- Live habit updates via Cloud Firestore
- Instant theme switching with ValueNotifier
- Week-focused progress tracking (last 7 days)
- Color-coded completion bars (green/orange/red)

## � Notes

- **Why no image storage?** Firebase Storage incurs costs after the free tier (1GB/month). To keep the app free, profile images are not persisted. Image picker package is available but not utilized.
- Habits reset daily (00:00 local time)
- Streak counter resets automatically if a day is missed
- All dates stored in UTC for timezone consistency

## �👤 Author

**Roman K** - [GitHub](https://github.com/roman-k5)


