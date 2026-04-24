# Staff Khata App 📱

**Staff Management App for Small Businesses**  
Attendance | Khata | Notes | Auto SMS

---

## 🚀 Features

- ✅ **Attendance Management** — P / A / OT marking with date picker
- ✅ **Worker Management** — Add, edit, search, soft-delete workers
- ✅ **Khata (Salary)** — Auto-calculate salary from attendance, track payments
- ✅ **Auto SMS** — Send payment SMS to worker automatically
- ✅ **WhatsApp** — Send payment summary via WhatsApp
- ✅ **Cashbook** — Income/expense tracking with categories
- ✅ **Notes** — Quick notes with share/copy functionality
- ✅ **Bilingual** — Hindi + English interface
- ✅ **Dark Mode** — Full dark theme support
- ✅ **Offline First** — SQLite for all local data

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| UI | Flutter + Material Design 3 |
| State | Provider |
| Local DB | SQLite (sqflite) |
| Settings | Hive |
| SMS | telephony + permission_handler |
| PDF | pdf + printing |
| Fonts | Google Fonts (Noto Sans) |

---

## 📦 Setup & Build

### Prerequisites
- Flutter SDK 3.x or higher
- Android SDK (API 21+)
- Java 17

### Steps

```bash
# 1. Get dependencies
flutter pub get

# 2. Run on device/emulator
flutter run

# 3. Build release APK
flutter build apk --release
```

Or use the PowerShell build script:
```powershell
.\build_apk.ps1
```

APK will be at: `build\app\outputs\flutter-apk\app-release.apk`

---

## 📁 Project Structure

```
lib/
├── main.dart                      # App entry point
├── core/
│   ├── database/
│   │   └── database_helper.dart   # SQLite CRUD operations
│   ├── models/
│   │   ├── worker.dart
│   │   ├── attendance_record.dart
│   │   └── payment.dart           # Payment, CashbookTransaction, Note
│   ├── providers/
│   │   ├── app_provider.dart      # Theme, language, settings
│   │   ├── worker_provider.dart
│   │   ├── attendance_provider.dart
│   │   ├── payment_provider.dart
│   │   ├── cashbook_provider.dart
│   │   └── notes_provider.dart
│   ├── services/
│   │   └── sms_service.dart       # SMS + WhatsApp
│   ├── theme/
│   │   └── app_theme.dart         # Light + dark themes
│   └── utils/
│       └── app_utils.dart         # Date, currency formatters
└── screens/
    ├── splash_screen.dart
    ├── onboarding_screen.dart
    ├── main_shell.dart            # Bottom navigation
    ├── home/
    │   └── home_screen.dart
    ├── attendance/
    │   ├── attendance_screen.dart
    │   └── attendance_history_screen.dart
    ├── workers/
    │   ├── worker_list_screen.dart
    │   ├── add_worker_screen.dart
    │   ├── worker_profile_screen.dart
    │   └── pay_worker_screen.dart
    ├── cashbook/
    │   ├── cashbook_screen.dart
    │   └── add_transaction_screen.dart
    ├── notes/
    │   └── notes_screen.dart
    ├── more/
    │   └── more_screen.dart
    └── settings/
        ├── settings_screen.dart
        └── sms_settings_screen.dart
```

---

## 📱 App Screens

| Screen | Description |
|--------|-------------|
| Splash | Animated logo with gradient |
| Onboarding | 3-page intro + business setup |
| Home | Dashboard with balance, attendance stats, quick actions |
| Attendance | Date-based P/A/OT marking |
| Attendance History | Calendar with color codes |
| Worker List | Search, swipe-to-delete |
| Add Worker | Photo, phone, wage, joining date |
| Worker Profile | Attendance + khata + pay button |
| Pay Worker | Amount, note, SMS/WhatsApp trigger |
| Cashbook | Income/expense with filters |
| Notes | Colorful sticky notes |
| More | Tools, settings, pro upgrade |
| SMS Settings | Template, language, history |

---

## 💰 Freemium Model

| Feature | Free | Pro (₹149/mo) |
|---------|------|---------------|
| Workers | 10 | Unlimited |
| Auto SMS | 5/day | Unlimited |
| PDF Reports | Basic | Detailed |
| Cloud Sync | ❌ | ✅ |
| Bulk SMS | ❌ | ✅ |
| Excel Export | ❌ | ✅ |

---

## 🎨 Design

- **Primary**: Blue `#1565C0`
- **Success**: Green `#28A745`  
- **Danger**: Red `#DC3545`
- **OT**: Orange `#FF9800`
- **Font**: Google Noto Sans (Hindi support)
- Material Design 3 components

---

## 📄 License

© 2026 Staff Khata App. All rights reserved.
