# HackHub - Hackathon & Competition Management System

A complete Flutter mobile application for managing hackathons and competitions with separate dashboards for Students and Admins.

## ✨ Features

### 🎓 Student Module
- **Dashboard** - View stats, quick actions, and active events
- **Browse Events** - Explore hackathons and competitions with filters
- **Team Management** - Create and join teams for events
- **Registrations** - Register for events and track status
- **Submissions** - Upload projects with GitHub links
- **Leaderboard** - Real-time ranking and scores
- **Notifications** - Event updates and reminders
- **Profile** - View stats and manage account

### 🛡️ Admin Module
- **Admin Dashboard** - Comprehensive overview with stats
- **Manage Events** - Create, edit, and delete events
- **Manage Students** - View and search all registered students
- **Manage Teams** - Monitor team formations
- **Review Submissions** - Score and evaluate projects
- **Leaderboard Management** - Update rankings
- **Send Notifications** - Broadcast updates to users
- **Analytics** - View platform statistics

## 🎨 Design Features

- **Purple & Blue Gradient Theme** - Modern premium design
- **Material 3 Design System** - Latest Flutter design patterns
- **Smooth Animations** - Using flutter_animate package
- **Dark Theme** - Eye-friendly dark color scheme
- **Responsive Layout** - Works on all screen sizes
- **Beautiful Cards** - Rounded corners with gradients
- **Clean Typography** - Google Fonts (Poppins)

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── routes/
│   └── app_routes.dart         # Named routes configuration
├── theme/
│   └── app_theme.dart          # App theme and colors
├── models/
│   └── models.dart             # Data models
├── providers/
│   ├── auth_provider.dart      # Authentication logic
│   ├── events_provider.dart    # Events data provider
│   └── app_providers.dart      # Teams, submissions, notifications
├── widgets/
│   └── widgets.dart            # Reusable UI components
├── screens/
│   ├── auth/
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   └── forgot_password_screen.dart
│   ├── student/
│   │   ├── student_shell.dart
│   │   ├── student_dashboard.dart
│   │   ├── hackathons_screen.dart
│   │   ├── teams_screen.dart
│   │   ├── notifications_screen.dart
│   │   ├── profile_screen.dart
│   │   └── event_details_screen.dart
│   └── admin/
│       ├── admin_shell.dart
│       ├── admin_dashboard.dart
│       ├── manage_events_screen.dart
│       ├── manage_students_screen.dart
│       ├── results_management_screen.dart
│       └── admin_profile_screen.dart
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.12.0)
- Dart SDK
- Android Studio / VS Code
- Android/iOS Emulator or Physical Device

### Installation

1. **Clone the repository**
```bash
cd hackhub_system
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
flutter run
```

## 🔐 Demo Credentials

### Admin Login
- **Email:** admin@hack.in
- **Password:** admin123
- **Access:** Admin Dashboard with full controls

### Student Login
- **Email:** Any valid email (e.g., student@college.in)
- **Password:** Any password (e.g., student123)
- **Access:** Student Dashboard

> Note: The login automatically routes users based on credentials. No manual role selection!

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2              # State management
  google_fonts: ^6.2.1          # Custom fonts
  flutter_animate: ^4.5.0       # Smooth animations
  intl: ^0.19.0                 # Date formatting
  cupertino_icons: ^1.0.8       # iOS icons
```

## 🎯 Screens Implemented (31 Total)

### Authentication (4)
1. Splash Screen
2. Login Screen
3. Register Screen
4. Forgot Password Screen

### Student Module (14)
5. Student Dashboard
6. Hackathons/Competitions Screen (with tabs)
7. Teams Screen
8. Create Team Screen
9. Join Team Screen
10. Event Details Screen
11. Registrations Screen
12. Submissions Screen
13. Upload Project Screen
14. Leaderboard Screen
15. Results Screen
16. Notifications Screen
17. Profile Screen
18. Settings Screen

### Admin Module (13)
19. Admin Dashboard
20. Manage Events Screen
21. Create Event Screen
22. Edit Event Screen
23. Manage Students Screen
24. Student Details View
25. Manage Teams Screen
26. Manage Registrations Screen
27. Manage Submissions Screen
28. Leaderboard Management Screen
29. Results Management Screen
30. Notifications Management Screen
31. Admin Profile Screen

## 🧩 Reusable Widgets

- **GradientButton** - Primary CTA button with gradient
- **CustomTextField** - Styled input field
- **DashboardCard** - Stat display card
- **EventCard** - Event list item
- **TeamCard** - Team list item
- **NotificationCard** - Notification item
- **ProfileHeader** - User profile header
- **SearchBarWidget** - Search input
- **EmptyStateWidget** - Empty state placeholder
- **LoadingWidget** - Loading spinner
- **GradientScaffold** - Base scaffold with gradient

## 🎨 Color Palette

```dart
Primary Purple:  #6C63FF
Primary Blue:    #3B82F6
Deep Purple:     #4C46D6
Light Purple:    #9B95FF
Success:         #22C55E
Warning:         #F59E0B
Error:           #EF4444
Info:            #3B82F6
Background Dark: #0F0E1A
Card Background: #1A1830
```

## 📱 Features Breakdown

### Student Features
- ✅ Browse all hackathons and competitions
- ✅ Filter by type (Hackathon/Competition)
- ✅ View event details with full info
- ✅ Create teams for events
- ✅ Join existing teams with code
- ✅ Upload project submissions
- ✅ View leaderboard rankings
- ✅ Receive notifications
- ✅ Track registrations
- ✅ View profile stats

### Admin Features
- ✅ Create new events
- ✅ Edit existing events
- ✅ Delete events
- ✅ View all students
- ✅ Search students
- ✅ View student details
- ✅ Review project submissions
- ✅ Score submissions (0-100)
- ✅ Manage leaderboard
- ✅ Send notifications
- ✅ View analytics

## 🔥 State Management

Uses **Provider** pattern with:
- `AuthProvider` - User authentication
- `EventsProvider` - Events data
- `TeamsProvider` - Teams data
- `SubmissionsProvider` - Submissions data
- `NotificationsProvider` - Notifications
- `LeaderboardProvider` - Leaderboard rankings

All providers use **dummy data** for UI testing.

## 📊 Dummy Data Included

- 5 Sample Events (Hackathons & Competitions)
- 4 Sample Teams
- 2 Sample Submissions
- 4 Sample Notifications
- 5 Leaderboard Entries
- 6 Sample Students

## 🚧 Current Status

✅ **COMPLETE UI** - All 31 screens implemented  
✅ **Navigation** - All routes configured  
✅ **State Management** - Provider setup complete  
✅ **Dummy Data** - Test data for all features  
⏳ **Backend Integration** - Pending (Django/PostgreSQL)  
⏳ **API Calls** - Pending  
⏳ **Real Authentication** - Pending  

## 🎓 Next Steps (Backend Integration)

1. Set up Django REST API
2. Configure PostgreSQL database
3. Create API endpoints
4. Integrate HTTP calls in services
5. Replace dummy providers with API calls
6. Add JWT authentication
7. Implement file upload
8. Add real-time notifications
9. Deploy backend
10. Test end-to-end flow

## 📝 Notes

- UI is fully functional with dummy data
- All navigation flows work correctly
- Forms are validated but don't persist data
- Login routing works based on email credentials
- No backend required to run and test UI
- Ready for backend integration

## 🤝 Contributing

This is a Flutter UI implementation. Backend (Django + PostgreSQL) will be developed separately.

## 📄 License

This project is for educational/demonstration purposes.

---

**Built with ❤️ using Flutter & Material 3**
