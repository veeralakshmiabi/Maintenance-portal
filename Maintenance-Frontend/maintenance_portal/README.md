# Maintenance Portal

A Flutter application for maintenance engineers to manage plant maintenance tasks, notifications, and work orders.

## Features

- **Login System**: Secure login with employee ID and password
- **Dashboard**: View available plants for maintenance
- **Plant Details**: Access plant-specific notifications and work orders
- **Notifications**: View and manage maintenance notifications sorted by priority
- **Work Orders**: Track and update work orders assigned to the logged-in user
- **Responsive Design**: Optimized for both mobile and tablet devices

## Project Structure

```
maintenance_portal/
├── lib/
│   ├── models/         # Data models
│   ├── pages/          # Application screens
│   ├── services/       # API and business logic
│   ├── widgets/        # Reusable UI components
│   └── main.dart       # Application entry point
├── assets/            # Images and other static assets
└── pubspec.yaml       # Project dependencies
```

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- An IDE (VS Code, Android Studio, etc.)

### Installation

1. Clone the repository
2. Navigate to the project directory
3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## Mock Data

This application uses mock data for demonstration purposes. In a production environment, these would be replaced with actual API calls to a backend service.

### Test Credentials

- **Employee ID**: EMP001
- **Password**: password123

## State Management

The application uses Provider for state management, making it easy to share and update data across the application.

## Responsive Design

The UI is designed to work on various screen sizes, from mobile phones to tablets, using Flutter's responsive design capabilities.

## Navigation

The application follows a logical navigation flow:

1. Login → Dashboard (List of Plants)
2. Dashboard → Plant Details
3. Plant Details → Notification/Work Order Details

## Future Enhancements

- Offline support with local database
- Push notifications for high-priority maintenance alerts
- Barcode/QR code scanning for equipment identification
- Image upload for maintenance documentation
- Integration with real backend APIs