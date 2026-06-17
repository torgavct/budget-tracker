# CostTrack

> A personal finance app built with Flutter & Firebase — track savings, set goals, and stay in control of your money.

<p align="center">
  <img src="screenshots/screenshot1.png" width="30%" alt="Home Screen" />
  &nbsp;&nbsp;
  <img src="screenshots/screenshot2.png" width="30%" alt="Goals Screen" />
  &nbsp;&nbsp;
  <img src="screenshots/screenshot3.png" width="30%" alt="Logs Screen" />
</p>

---

## 📖 About

**CostTrack** is a mobile app designed to help users easily track and manage their personal savings and expenses. The app provides a clear overview of your financial status, lets you create savings goals, and log transactions in real time.

All information is gathered in one place — giving you better control over your money and helping you make more informed decisions about your personal finances.

CostTrack is primarily aimed at young adults and students, but can be used by anyone who wants a simple, visual, and interactive tool for saving money and following their financial goals. It's designed to be intuitive and easy to use, without requiring any advanced knowledge of finance.

---

## Features

- 🔐 **Authentication** — Register and log in securely via Firebase Authentication
- 🏠 **Home Screen** — View your total saved amount, updated live from Firestore
- ➕ **Add Log** — Log new savings amounts with a single tap
- ➖ **Withdraw** — Deduct amounts from your total balance
- 🎯 **Goal Tracking** — Set and monitor your personal savings goals
- 📋 **Transaction Logs** — All savings transactions stored persistently in Firestore
- 🌙 **Dark Mode** — Toggle between light and dark themes
- 📊 **Performance Monitoring** — Firebase Performance Monitoring for startup time and optimization

---

## Navigation

The app uses a bottom navigation bar with four pages:

| Tab | Description |
|-----|-------------|
| 🎯 Goals | View and manage savings goals |
| 🏠 Home | Dashboard with live savings total |
| 📋 Logs | Transaction history |
| 👤 Profile | Account settings and preferences |

---

##  Tech Stack

| Technology | Purpose |
|------------|---------|
| [Flutter](https://flutter.dev/) | Cross-platform UI framework |
| [Dart](https://dart.dev/) | Programming language |
| [Firebase Authentication](https://firebase.google.com/docs/auth) | User login & registration |
| [Cloud Firestore](https://firebase.google.com/docs/firestore) | Real-time database & storage |
| [Firebase Performance Monitoring](https://firebase.google.com/docs/perf-mon) | App performance tracking |
| [Provider](https://pub.dev/packages/provider) | State management |

---

## Architecture

- **Self-contained widgets** — Each screen/widget manages its own state and content independently, avoiding cross-branch dependencies in the widget tree
- **Provider** — Used for app-wide state management where needed
- **Real-time updates** — Live Firestore listeners push savings totals to the UI instantly
- **Form validation** — All user input is validated (e.g. strong password requirements, numeric amounts)

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x or later)
- [Dart SDK](https://dart.dev/get-dart)
- A Firebase project configured for Android/iOS

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/costtrack.git
   cd costtrack
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a project at [console.firebase.google.com](https://console.firebase.google.com)
   - Add your `google-services.json` (Android) and/or `GoogleService-Info.plist` (iOS)
   - Enable **Authentication**, **Firestore**, and **Performance Monitoring**

4. **Run the app**
   ```bash
   flutter run
   ```

---

## Project Structure

```
lib/
├── main.dart
├── models/          # Data models (transaction, goal, user)
├── providers/       # Provider state management
├── screens/         # App screens (Home, Goals, Logs, Profile)
├── services/        # Firebase service classes
└── widgets/         # Reusable UI components
```

---

## 📸 Screenshots

> Place your screenshots in a `/screenshots` folder in the root of the project and name them `screenshot1.png`, `screenshot2.png`, and `screenshot3.png`.

---

##  Security

- Passwords are validated for strength before account creation
- All user data is stored per-user in Firestore with authenticated access rules
- Firebase security rules restrict data access to the authenticated owner

---

