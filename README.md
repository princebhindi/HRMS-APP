<div align="center">

# 📱 HRMS Employee Mobile App

### A premium Flutter mobile companion for the HRMS platform

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android_%7C_iOS-lightgrey?logo=android)](https://github.com/princebhindi/HRMS-APP)
[![API](https://img.shields.io/badge/API-hrmsAPI-512BD4?logo=dotnet)](https://github.com/princebhindi/hrmsAPI)

*Part of the full-stack [HRMS ecosystem](https://github.com/princebhindi/hrmsAPI)*

</div>

---

## 🌟 Overview

The **HRMS Employee App** is a cross-platform Flutter application designed for employees to manage their HR activities on the go. Built with a glassmorphism design language and backed by a production ASP.NET Core API with Redis caching and JWT authentication.

---

## ✨ Features

### 🟢 Live Punch-In / Punch-Out
- Mark attendance directly from your phone with one tap
- Smart auto-status: `Present` (before 9:30 AM) or `Late` (after 9:30 AM)
- Backend automatically calculates `TotalHours` on Punch-Out
- Real-time banner on the overview screen reflects current shift state

### 📊 Personal Dashboard
- At-a-glance personal KPI cards — total attendance, leaves, salary, and notifications
- Overview of today's attendance status at the top of the home screen

### 📅 Attendance Log
- Full personal attendance history with check-in and check-out times
- Status badges: Present, Late, Absent, Half-Day

### 🌴 Leave History
- View all personal leave requests with their status
- Pending, Approved, and Rejected states displayed with color-coded badges

### 💰 Salary Slips
- View personal salary records fetched securely from the backend

### 👤 Profile
- View employee details decoded from the JWT token
- One-tap logout with secure token clearance

---

## 📁 Project Structure

```
lib/
├── main.dart                      # App entry point, routing, theme setup
├── constants/
│   └── app_constants.dart         # All API endpoint URLs in one place
├── screens/
│   ├── login_screen.dart          # Animated glassmorphism login UI
│   └── home_screen.dart           # Tabbed main screen
│       ├── _buildOverviewTab()    # Stats + Punch-In/Punch-Out card
│       ├── _buildAttendanceTab()  # Attendance list with status
│       ├── _buildLeavesTab()      # Leave history list
│       └── _buildProfileTab()     # Employee profile + logout
└── services/
    ├── auth_service.dart           # JWT storage, decode, & clear
    └── api_service.dart            # All REST API calls + client-side filtering
```

---

## 🛠️ Tech Stack

| Package | Version | Purpose |
|---|---|---|
| `http` | ^1.2.0 | REST API communication |
| `shared_preferences` | ^2.2.2 | Persistent JWT token storage |
| `jwt_decoder` | ^2.0.1 | Decode employee claims from token |
| `google_fonts` | ^6.1.0 | Inter + Outfit premium typography |

---

## 🔐 Security & Auth Flow

```
1. Employee enters username & password
2. App POSTs to /api/User/login
3. Backend returns JWT token
4. Token is stored in SharedPreferences (device-level persistent storage)
5. JWT is decoded to extract: username, empId, role
6. Every subsequent API call includes: Authorization: Bearer <token>
7. Logout clears SharedPreferences completely
```

### Smart Data Filtering
The API returns all records. The app filters results client-side by `empId` for security and simplicity — the same approach used in the Angular Employee Portal:

```dart
// Only show this employee's records
jsonResponse['data'] = all
  .where((item) =>
    item['empId']?.toString().toLowerCase() == empId?.toLowerCase())
  .toList();
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK 3.x](https://flutter.dev/docs/get-started/install)
- Android Studio / Xcode (for emulator) or a physical device
- The [HRMS Backend API](https://github.com/princebhindi/hrmsAPI) running

### Installation

```bash
# Clone this repository
git clone https://github.com/princebhindi/HRMS-APP.git
cd HRMS-APP

# Install dependencies
flutter pub get

# Run on connected device/emulator
flutter run
```

### Configuration

To point the app at a different API (e.g., local dev), edit:

```dart
// lib/constants/app_constants.dart
class AppConstants {
  static const String baseUrl = 'https://hrmsapi-nwri.onrender.com/api';
  // Change to 'http://10.0.2.2:5000/api' for Android emulator local dev
}
```

---

## 🎨 Design System

The app features a premium **glassmorphism** design with:
- **Dark gradient backgrounds** (`#0F172A` → `#1E293B`)
- **Indigo-Purple accent palette** (`#6366F1` → `#A855F7`)
- **Inter** (body text) + **Outfit** (headings) — Google Fonts
- **Frosted glass cards** with subtle shadows and borders
- **Smooth state transitions** and animated loading indicators

---

## 🔗 Related Repositories

| Repository | Description |
|---|---|
| [hrmsAPI](https://github.com/princebhindi/hrmsAPI) | ASP.NET Core backend + Angular web frontend |
| [HRMS-APP](https://github.com/princebhindi/HRMS-APP) | This Flutter mobile app |

---

<div align="center">

**Built with ❤️ using Flutter, Dart, and the HRMS ASP.NET Core API**

</div>
