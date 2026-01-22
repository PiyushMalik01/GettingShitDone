# Industrial Operations App

A Flutter application for managing industrial operations with role-based access control, offline support, and an AI-powered dashboard.

## Features

### Authentication
- Simple email/password login
- Role-based access (Owner & Staff)
- Demo accounts (use email containing "owner" for Owner role, any other email for Staff role)

### Dashboard
- **Ask Questions**: Natural language interface to query your business data
- **Suggested Questions**: Quick access to common queries
- **Real-time Answers**: Get instant insights about revenue, expenses, profit, orders, and stock
- **Quick Stats**: Overview of key metrics

### Data Entry
- **Orders Management**: Create, view, and manage customer orders
- **Expenses Tracking**: Record and monitor business expenses (Owner only)
- **Stock Management**: Track inventory levels

### Technical Features
- **Clean Architecture**: Separation of concerns with domain, data, and presentation layers
- **State Management**: BLoC pattern for predictable state management
- **Offline Support**: Local SQLite database for offline data storage
- **Dependency Injection**: GetIt for service location
- **Role-Based Routing**: Access control based on user roles
- **Responsive Design**: Clean and simple UI focused on efficiency

## Architecture

The project follows Clean Architecture principles:

```
lib/
├── main.dart                  # App entry point
└── src/
    ├── app.dart              # Main app configuration
    ├── core/
    │   ├── config/           # App configuration
    │   ├── di/               # Dependency injection
    │   └── navigation/       # Routing configuration
    ├── data/
    │   ├── datasources/      # Data sources (local database)
    │   ├── models/           # Data models
    │   └── repositories/     # Repository implementations
    ├── domain/
    │   ├── entities/         # Business entities
    │   ├── repositories/     # Repository interfaces
    │   └── usecases/         # Business logic
    └── presentation/
        ├── common/           # Shared widgets and theme
        └── features/         # Feature modules
            ├── auth/         # Authentication
            ├── dashboard/    # Dashboard with Q&A
            └── data_entry/   # Data entry forms
```

## Getting Started

### Prerequisites
- Flutter SDK (>=3.9.2)
- Dart SDK
- Android Studio / VS Code

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd test1
```

2. Install dependencies
```bash
flutter pub get
```

3. Run the app
```bash
flutter run
```

## Usage

### Login
- **Owner Account**: Use email containing "owner" (e.g., owner@example.com)
- **Staff Account**: Use any other email (e.g., staff@example.com)
- Password can be anything (demo mode)

### Dashboard Questions
Ask natural language questions like:
- "What is my total revenue?"
- "What are my total expenses?"
- "What is my profit?"
- "How many orders do I have?"
- "What is in stock?"

### Adding Data

#### Orders
1. Navigate to Orders from the menu
2. Tap the + button
3. Fill in customer name, product, quantity, price, and status
4. Submit the form

#### Expenses (Owner only)
1. Navigate to Expenses from the menu
2. Tap the + button
3. Select category, add description and amount
4. Submit the form

#### Stock
1. Navigate to Stock from the menu
2. Tap the + button
3. Add product name, quantity, and unit
4. Submit the form

## Role-Based Access

### Owner Role
- Full access to all features
- Dashboard
- Orders management
- Expenses management
- Stock management

### Staff Role
- Limited access
- Dashboard
- Orders management
- Stock management
- **No access** to Expenses

## Offline Support

The app uses SQLite for local data storage:
- All data is stored locally first
- Data is marked as "unsynced" until it syncs with a remote server (feature ready for implementation)
- The app works completely offline
- Sync mechanism is ready for integration with your backend API

## Dependencies

### Production
- `flutter_bloc`: State management
- `equatable`: Value equality
- `get_it`: Dependency injection
- `go_router`: Navigation
- `shared_preferences`: Simple key-value storage
- `sqflite`: Local database
- `path_provider`: File system paths
- `intl`: Internationalization
- `logger`: Logging

### Development
- `flutter_test`: Testing framework
- `flutter_lints`: Linting rules

## Future Enhancements

1. **Backend Integration**
   - Connect to REST API or GraphQL
   - Real-time sync
   - Push notifications

2. **Advanced Analytics**
   - Charts and graphs
   - Trend analysis
   - Forecasting

3. **AI Improvements**
   - More sophisticated question answering
   - Predictive insights
   - Recommendations

4. **Additional Features**
   - Export data (PDF, CSV)
   - Multi-language support
   - Dark mode
   - Advanced search and filters

## Testing

Run tests:
```bash
flutter test
```

Analyze code:
```bash
flutter analyze
```

## License

This project is private and proprietary.

## Support

For support, please contact the development team.
