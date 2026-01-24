# Habitly - Habit Tracker

A beautiful and intuitive Flutter app designed to help you build consistency, one day at a time. Track your daily habits, monitor your progress, and celebrate your wins with real-time statistics and streak tracking.

## ✨ Features

- **Dark & Light Theme**: Seamlessly switch between dark and light modes with a single tap
- **Real-Time Habit Tracking**: Add, edit, and delete habits with instant updates
- **Weekly Statistics**: Monitor your habit completion rates with visual progress bars
- **Streak Tracking**: Track consecutive days of habit completion with automatic failure detection
- **User Authentication**: Secure Firebase authentication with email and Google Sign-In
- **Cloud Sync**: All your habits and data sync across devices with Cloud Firestore
- **Bottom Navigation**: Easy navigation between Home, Stats, and Profile screens
- **User Profile**: Manage your account, privacy settings, and theme preferences
- **Responsive UI**: Optimized for all screen sizes with adaptive layouts

## 🛠️ Tech Stack

- **Framework**: Flutter (Dart)
- **Backend**: Firebase (Authentication, Cloud Firestore, Storage)
- **State Management**: ValueNotifier for theme management
- **Real-time Database**: Cloud Firestore
- **Image Handling**: image_picker for profile photos
- **HTTP**: For API calls
- **Icons**: Material Design Icons, Cupertino Icons

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point with theme system
├── homescreen.dart           # Main habit tracking interface
├── stats_screen.dart         # Weekly statistics and analytics
├── profile.dart              # User profile and settings
├── login_screen.dart         # Email login
├── signup_screen.dart        # User registration
├── welcomescreen.dart        # Initial authentication choice
├── account_privacy.dart      # Account and privacy settings
├── models/                   # Data models
│   └── habit_model.dart      # Habit data structure
└── services/                 # Firebase and API services
    └── firestore_service.dart # Cloud Firestore operations
```

## 🎨 Color Scheme

**Dark Mode**:
- Scaffold: `#0A0E27`
- Cards: `#1A1F3A`
- Text: White
- Accent: `#00C853` (Green)

**Light Mode**:
- Scaffold: White
- Cards: Light Gray
- Text: Dark Gray
- Accent: `#00C853` (Green)

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.10.4 or higher)
- Dart SDK
- Firebase project setup
- Android Studio or Xcode for emulator/device testing

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/roman-k5/Habit-Tracker.git
   cd habit_tracker
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**:
   - Set up a Firebase project at [firebase.google.com](https://firebase.google.com)
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in the respective platform directories

4. **Run the app**:
   ```bash
   flutter run
   ```

## 📱 Usage

### Adding a Habit
1. Tap the **+** button on the Home screen
2. Enter the habit name (e.g., "Morning Run")
3. Add a subtitle (e.g., "30 mins")
4. Set a streak goal (default: 30 days)
5. Tap **Add**

### Tracking Your Progress
- **Check off**: Tap the checkbox to mark a habit as completed for the day
- **Uncheck**: Tap again to mark as incomplete
- **Real-time Updates**: Changes sync instantly to Cloud Firestore

### Viewing Statistics
- Tap the **Stats** tab to see weekly completion rates
- Color-coded progress bars:
  - 🟢 Green (80%+): Excellent consistency
  - 🟠 Orange (50-79%): Good progress
  - 🔴 Red (<50%): Needs improvement
- Track your most consistent habit and overall completion rate

### Profile & Settings
- Tap the **Profile** tab to view your account
- Toggle between Dark and Light themes
- Manage privacy settings
- Update your profile information

## 🔒 Security

- Firebase Authentication for secure user access
- Cloud Firestore security rules to protect user data
- Password encryption for sensitive information
- No hardcoded API keys or credentials

## 🎯 Key Metrics Tracked

1. **Days on App**: Total days since account creation
2. **Consistent Days**: Days with at least one completed habit
3. **Most Consistent Habit**: Habit with the highest completion rate
4. **Completion Rate by Habit**: Individual habit completion percentages

## 🔄 Real-Time Updates

All data updates are real-time using:
- Cloud Firestore StreamBuilder for live habit changes
- ValueNotifier for instant theme updates
- Automatic date-based calculations for streaks and consistency

## 📝 Notes

- Habits reset daily (00:00 local time)
- Streak counter automatically resets if a day is missed
- All dates are stored in UTC for consistency across timezones
- Profile images can't be changed.

## 🤝 Contributing

Contributions are welcome! Feel free to open issues or submit pull requests for improvements.

## 📄 License

This project is open source and available under the MIT License.

## 👤 Author

**Roman Karki** - [GitHub Profile](https://github.com/roman-k5)

---

**Build consistency, one day at a time.** ✨


