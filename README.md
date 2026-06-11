<div align="center">

# 🌙 Dreamly

### *Sleep Smarter. Wake Better.*

**A beautiful, feature-rich Sleep Quality Analyzer built with Flutter & SQLite**

[**View on GitHub →**](https://github.com/HazhanHallwan/dreamly)

---

</div>

## 📖 About

**Dreamly** is a local-first, privacy-respecting sleep tracker that helps you understand and improve your sleep quality over time. Log your nightly sleep, rate how rested you feel, track trends, set goals, and receive gentle bedtime reminders — all stored securely on your device with no account required.

> Built entirely with Flutter and SQLite. No cloud. No ads. No data collection.

---

## ✨ Features

### 🛏️ Sleep Logging
- Record **bed time** and **wake time** with a clean time picker
- Auto-calculated **sleep duration** shown in real time
- Rate your night with a **1–5 star quality slider**
- Choose your **morning mood** from 5 expressive emoji options
- Add optional **freeform notes** about your sleep
- **Edit any past entry** at any time

### 📊 Stats & Insights
- **Sleep Score** (0–100) combining duration and quality — shown on every entry
- **Home dashboard** with total nights, average sleep, and average quality
- **7-day bar chart** showing your sleep duration history (powered by fl_chart)
- **Quality distribution bars** showing your 1–5 star breakdown
- **Best night** highlight card

### 🔥 Streaks & Goals
- **Consecutive day streak** — tracks how many nights in a row you've logged
- **Sleep goal** with animated progress bar — set your target (4–12 h)
- **Quick goal presets**: 6h · 6.5h · 7h · 7.5h · 8h · 8.5h · 9h

### 💡 Personalized Tips
- Smart tip card on the home screen that changes based on your real data
- Covers: low sleep hours, oversleeping, poor quality, streak milestones, and more

### 🔔 Bedtime Reminders
- Daily push notification at your chosen bedtime
- Full **time picker** with purple-themed UI
- **Quick preset times**: 9 PM · 9:30 · 10 PM · 10:30 · 11 PM · 11:30 PM
- **Test notification** button to verify setup
- Auto-reschedules on every app start (survives reinstalls & reboots)
- Toggle on/off in Settings

### 🗂️ History
- Full history list sorted newest-first
- **Swipe left** to quickly delete an entry
- Tap **Edit** or **Delete** buttons on any card

### ⚙️ Settings
- Set your **sleep goal** (hours per night)
- Configure **bedtime reminder** time
- Recommended sleep ranges by age group

---

## 🎨 Design

| Token | Value |
|---|---|
| Background | `#0D0520` Deep space purple |
| Surface | `#1A0A35` Dark violet |
| Card | `#251545` Muted purple |
| Primary | `#7B2FBE` Vivid purple |
| Accent | `#B57BEE` Soft lavender |
| Text primary | `#EEE4FF` Near white |
| Text secondary | `#AA8FCC` Muted lavender |

All UI uses **Material 3** dark theme with custom color tokens, gradient cards, and animated transitions.

---

## 🏗️ Tech Stack

| Package | Purpose |
|---|---|
| [`flutter`](https://flutter.dev) | Cross-platform UI framework |
| [`sqflite`](https://pub.dev/packages/sqflite) | Local SQLite database |
| [`path`](https://pub.dev/packages/path) | DB file path resolution |
| [`fl_chart`](https://pub.dev/packages/fl_chart) | Sleep duration bar charts |
| [`intl`](https://pub.dev/packages/intl) | Date & time formatting |
| [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) | Daily bedtime reminders |
| [`timezone`](https://pub.dev/packages/timezone) | Accurate timezone-aware scheduling |
| [`flutter_timezone`](https://pub.dev/packages/flutter_timezone) | Fetch device's local timezone |

---

## 📁 Project Structure

```
lib/
├── main.dart                        # App entry point + notification bootstrap
│
├── theme/
│   └── app_theme.dart               # Purple dark theme, colors, and tokens
│
├── models/
│   └── sleep_entry.dart             # SleepEntry model + sleep score logic
│
├── database/
│   └── database_helper.dart         # SQLite CRUD, stats, streak, settings
│
├── services/
│   └── notification_service.dart    # Local notifications + timezone setup
│
├── screens/
│   ├── main_screen.dart             # Bottom nav shell + FAB
│   ├── home_tab.dart                # Dashboard: streak, goal, tip, last night
│   ├── history_tab.dart             # Full entry list with swipe-to-delete
│   ├── stats_tab.dart               # Charts and quality distribution
│   ├── add_sleep_screen.dart        # Log new / Edit existing entry
│   └── settings_screen.dart         # Goal, reminder, about
│
└── widgets/
    ├── sleep_card.dart              # Entry card with score badge
    └── quality_stars.dart           # 1–5 star row widget
```

---

## 🗄️ Database Schema

```sql
-- Version 2

CREATE TABLE sleep_entries (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  date            TEXT    NOT NULL,   -- YYYY-MM-DD
  bedTime         TEXT    NOT NULL,   -- HH:MM
  wakeTime        TEXT    NOT NULL,   -- HH:MM
  durationMinutes INTEGER NOT NULL,   -- auto-calculated
  quality         INTEGER NOT NULL,   -- 1–5
  mood            TEXT    NOT NULL,   -- Happy | Neutral | Tired | Stressed | Groggy
  notes           TEXT,
  createdAt       TEXT    NOT NULL    -- ISO 8601
);

CREATE TABLE settings (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
  -- Keys: sleep_goal_hours, reminder_enabled, reminder_hour, reminder_minute
);
```

---

## 🚀 Getting Started

### Prerequisites

| Tool | Minimum Version |
|---|---|
| Flutter SDK | 3.10.0 |
| Dart | 3.0.0 |
| Android SDK | API 21+ (Android 5.0) |
| Xcode | 14+ (for iOS) |

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/HazhanHallwan/dreamly.git
cd dreamly

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

### Android Notification Setup

The following permissions are required in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

And inside `<application>`:

```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>

<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
        <category android:name="android.intent.category.DEFAULT"/>
    </intent-filter>
</receiver>
```

### iOS Notification Setup

In `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter
import UserNotifications

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate =
          self as UNUserNotificationCenterDelegate
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

---

## 📱 Screens Overview

| Screen | Description |
|---|---|
| **Home** | Greeting, streak badge, 3 stat cards, goal progress, smart tip, last night card |
| **Log Sleep** | Date · Bed time · Wake time · Quality stars · Mood emoji · Notes |
| **Edit Entry** | Same form as Log, pre-filled with existing data |
| **History** | All entries, swipe-to-delete, edit button on each card |
| **Stats** | Avg duration, avg quality, total nights, 7-day chart, quality distribution |
| **Settings** | Bedtime reminder toggle + time picker + presets, sleep goal slider |

---

## 🧮 Sleep Score Formula

Each entry receives a **0–100 Sleep Score**:

```
Duration Score  = min(durationMinutes / 480, 1.0) × 50   // 8h = full 50 pts
Quality Score   = (rating / 5.0) × 50                     // 5 stars = full 50 pts
Sleep Score     = Duration Score + Quality Score
```

| Score | Label |
|---|---|
| 85–100 | 🟢 Excellent |
| 70–84 | 🟡 Good |
| 55–69 | 🟠 Fair |
| 40–54 | 🔴 Poor |
| 0–39 | ⚫ Terrible |


---

## 🗺️ Roadmap

- [ ] Calendar view (monthly sleep grid)
- [ ] CSV / JSON export
- [ ] Sleep phases (deep / light / REM manual input)
- [ ] Custom tags (caffeine, exercise, stress, alcohol)
- [ ] Weekly & monthly report cards
- [ ] Widget for home screen (Android / iOS)
- [ ] Backup & restore

---

<div align="center">

Made with 💜 by [Hazhan Hallwan](https://github.com/HazhanHallwan)

⭐ If you find Dreamly useful, please consider giving it a star on [GitHub](https://github.com/HazhanHallwan/dreamly)!

</div>