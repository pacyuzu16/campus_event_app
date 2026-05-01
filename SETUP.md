# Campus Event App — Setup Guide
**Group 14 | Reg. No: 223006944 & 223007061**

## Prerequisites
- Flutter SDK 3.3+ installed
- Android Studio / VS Code with Flutter extension
- Android Emulator or physical device (Android / iOS)

## Steps to Run

### 1. Create a new Flutter project (if starting fresh)
```bash
flutter create campus_event_app
cd campus_event_app
```

### 2. Replace the generated files with this project
Copy the `lib/` folder and `pubspec.yaml` from this folder into your Flutter project, replacing the defaults.

### 3. Install dependencies
```bash
flutter pub get
```

### 4. Run the app
```bash
# On connected device / emulator
flutter run

# Debug mode with hot reload
flutter run --debug

# Release build
flutter build apk --release
```

## Demo Accounts
| Role      | Email                | Password      |
|-----------|----------------------|---------------|
| Student   | student@ur.ac.rw     | student123    |
| Organizer | organizer@ur.ac.rw   | organizer123  |
| Admin     | admin@ur.ac.rw       | admin123      |

These credentials are shown directly on the login screen under **Demo Accounts**.

## Project Structure
```
lib/
├── main.dart                    # Entry point
├── theme/
│   └── app_theme.dart           # Colours, typography, component styles
├── models/
│   ├── event.dart               # Event model
│   └── user_model.dart          # UserModel + UserRole enum
├── services/
│   ├── api_service.dart         # REST API (mock data, swap in real API)
│   └── database_service.dart    # SQLite via sqflite
├── providers/
│   ├── auth_provider.dart       # Login / logout state
│   └── events_provider.dart     # Events, filters, RSVP, save
├── router/
│   ├── app_router.dart          # GoRouter + role-based redirects
│   ├── student_shell.dart       # Bottom nav for students
│   ├── organizer_shell.dart     # Bottom nav for organizers
│   └── admin_shell.dart         # Bottom nav for admins
├── screens/
│   ├── splash/                  # Animated splash screen
│   ├── auth/                    # Login + Register
│   ├── home/                    # Student home (featured events)
│   ├── events/                  # Events list with filters
│   ├── event_detail/            # Full event page + RSVP + save
│   ├── my_events/               # Saved & RSVP'd events (SQLite)
│   ├── organizer/               # Dashboard + Create/Edit form
│   └── admin/                   # Dashboard (charts) + Events + Users
└── widgets/
    ├── event_card.dart          # EventCard + FeaturedEventCard
    └── stats_card.dart          # Admin stats widget
```

## Switching to Real API
In `lib/services/api_service.dart`:
1. Set `_useMockData = false`
2. Update `_baseUrl` to your server URL
3. The method signatures stay the same — only the HTTP calls activate

## Colour Palette
| Name       | Hex       | Usage                      |
|------------|-----------|----------------------------|
| Primary    | `#0A2540` | Nav bar, headings          |
| Accent     | `#6366F1` | Buttons, chips, links      |
| Background | `#F5F7FA` | Scaffold background        |
| Academic   | `#6366F1` | Academic category          |
| Sports     | `#10B981` | Sports category            |
| Social     | `#F59E0B` | Social category            |
| Tech       | `#06B6D4` | Tech category              |
