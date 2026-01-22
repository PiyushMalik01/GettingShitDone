# Development Guide - Industrial Operations App

## Project Structure Overview

This Flutter application has been built following Clean Architecture principles and industry best practices. This guide explains how to work with and extend the codebase.

## Architecture Layers

### 1. Domain Layer (`lib/src/domain/`)
The innermost layer containing business logic and entities.

**Entities** (`entities/`):
- `User`: User account information with role
- `UserRole`: Enum for Owner/Staff roles
- `Order`: Customer order entity
- `Expense`: Business expense entity
- `Stock`: Inventory item entity

**Repositories** (`repositories/`):
- Abstract interfaces defining data operations
- No implementation details, only contracts
- Used by presentation layer through dependency injection

### 2. Data Layer (`lib/src/data/`)
Implements the repository interfaces with actual data sources.

**Data Sources** (`datasources/`):
- `LocalDatabase`: SQLite database for offline storage
- Handles CRUD operations for all entities
- Ready for remote data source integration

**Repositories** (`repositories/`):
- Concrete implementations of domain repository interfaces
- Handle data synchronization logic
- Manage offline/online state

### 3. Presentation Layer (`lib/src/presentation/`)
UI components and state management.

**Features** (`features/`):
Each feature module contains:
- `pages/`: Screen widgets
- `bloc/`: State management (Events, States, BLoCs)

**Common** (`common/`):
- `theme.dart`: App-wide theme configuration
- `widgets.dart`: Reusable UI components

## State Management

The app uses the **BLoC (Business Logic Component)** pattern:

### BLoC Flow:
1. **Event**: User action triggers an event
2. **BLoC**: Processes the event, calls repository
3. **State**: Emits new state with updated data
4. **UI**: Rebuilds based on new state

### Example: Adding an Order
```dart
// 1. User submits form -> Event
context.read<OrdersBloc>().add(OrderCreateRequested(order));

// 2. BLoC processes -> calls repository
await ordersRepository.createOrder(event.order);

// 3. BLoC emits new state
emit(OrdersLoaded(updatedOrders));

// 4. UI rebuilds with BlocBuilder
BlocBuilder<OrdersBloc, OrdersState>(
  builder: (context, state) {
    if (state is OrdersLoaded) {
      return ListView(children: state.orders.map(...));
    }
  }
)
```

## Dependency Injection

The app uses **GetIt** for dependency injection.

### Setup (`lib/src/core/di/dependency_injection.dart`):
```dart
// Register dependencies
getIt.registerLazySingleton<OrdersRepository>(
  () => OrdersRepositoryImpl(getIt<LocalDatabase>()),
);

// Access anywhere in the app
final ordersRepo = getIt<OrdersRepository>();
```

### Benefits:
- Loose coupling
- Easy testing (mock dependencies)
- Single source of truth for instances

## Navigation

Uses **go_router** with role-based access control.

### Adding a New Route:
```dart
GoRoute(
  path: '/new-feature',
  builder: (context, state) => const NewFeaturePage(),
  redirect: (context, state) => _checkRole(UserRole.owner), // Optional
),
```

## Adding New Features

### Step 1: Define Domain Entity
```dart
// lib/src/domain/entities/new_entity.dart
class NewEntity extends Equatable {
  final String id;
  final String name;
  
  const NewEntity({required this.id, required this.name});
  
  @override
  List<Object?> get props => [id, name];
}
```

### Step 2: Create Repository Interface
```dart
// lib/src/domain/repositories/new_repository.dart
abstract class NewRepository {
  Future<List<NewEntity>> getAll();
  Future<void> create(NewEntity entity);
}
```

### Step 3: Implement Repository
```dart
// lib/src/data/repositories/new_repository_impl.dart
class NewRepositoryImpl implements NewRepository {
  final LocalDatabase _db;
  
  NewRepositoryImpl(this._db);
  
  @override
  Future<List<NewEntity>> getAll() async {
    // Implementation
  }
}
```

### Step 4: Create BLoC
```dart
// lib/src/presentation/features/new_feature/bloc/new_bloc.dart
// Define Events, States, and BLoC
```

### Step 5: Build UI
```dart
// lib/src/presentation/features/new_feature/pages/new_page.dart
class NewPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<NewBloc>()..add(LoadRequested()),
      child: NewView(),
    );
  }
}
```

### Step 6: Register Dependencies
```dart
// In lib/src/core/di/dependency_injection.dart
getIt.registerLazySingleton<NewRepository>(
  () => NewRepositoryImpl(getIt<LocalDatabase>()),
);

getIt.registerFactory<NewBloc>(
  () => NewBloc(repository: getIt<NewRepository>()),
);
```

## Database Operations

### Adding a New Table:
```dart
// In LocalDatabase._createDB()
await db.execute('''
  CREATE TABLE new_table (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    value REAL NOT NULL
  )
''');
```

### Adding CRUD Methods:
```dart
// In LocalDatabase class
Future<void> insertNewEntity(NewEntity entity) async {
  final db = await database;
  await db.insert('new_table', {
    'id': entity.id,
    'name': entity.name,
  });
}
```

## Testing

### Unit Testing BLoCs:
```dart
test('emits [Loading, Loaded] when data loads successfully', () {
  whenListen(
    bloc,
    Stream.fromIterable([Loading(), Loaded(data)]),
  );
  
  expect(bloc.state, Loading());
  // Test assertions
});
```

### Widget Testing:
```dart
testWidgets('displays data correctly', (tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.text('Expected Text'), findsOneWidget);
});
```

## Common Patterns

### Form Validation:
```dart
TextFormField(
  validator: (value) {
    if (value?.isEmpty ?? true) return 'Required';
    if (double.tryParse(value!) == null) return 'Invalid number';
    return null;
  },
)
```

### Loading States:
```dart
BlocBuilder<DataBloc, DataState>(
  builder: (context, state) {
    if (state is Loading) return LoadingWidget();
    if (state is Error) return ErrorWidget(state.message);
    if (state is Loaded) return DataList(state.data);
    return EmptyStateWidget();
  },
)
```

### Modal Dialogs:
```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  builder: (context) => FormWidget(),
);
```

## Best Practices

1. **Always use BLoC events** - Never modify state directly
2. **Keep widgets small** - Break down into smaller, reusable components
3. **Use const constructors** - Improve performance
4. **Handle all states** - Loading, Error, Success, Empty
5. **Validate user input** - Both on client and server (when integrated)
6. **Use equatable** - For easy state comparison in BLoCs
7. **Follow naming conventions**:
   - Files: `snake_case.dart`
   - Classes: `PascalCase`
   - Variables: `camelCase`
   - Constants: `UPPER_SNAKE_CASE`

## Performance Tips

1. **Use const widgets** where possible
2. **Avoid rebuilding entire trees** - Use BlocBuilder/BlocListener
3. **Lazy load data** - Pagination for large lists
4. **Dispose controllers** - Prevent memory leaks
5. **Use keys** - For list items and stateful widgets

## Debugging

### Useful Commands:
```bash
# Analyze code
flutter analyze

# Run tests
flutter test

# Check outdated packages
flutter pub outdated

# Clean build
flutter clean

# Run with verbose logging
flutter run -v
```

### BLoC Debugging:
Add Bloc Observer to log all state changes:
```dart
class SimpleBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    print('${bloc.runtimeType} $change');
  }
}
```

## Next Steps for Production

1. **Backend Integration**:
   - Create remote data sources
   - Implement sync logic
   - Add authentication tokens
   - Handle network errors

2. **Security**:
   - Secure token storage
   - Encrypt sensitive data
   - Implement proper authentication
   - Add authorization checks

3. **Analytics**:
   - Add Firebase Analytics
   - Track user behavior
   - Monitor crashes
   - Performance monitoring

4. **Testing**:
   - Increase test coverage
   - Add integration tests
   - UI/UX testing
   - Performance testing

5. **CI/CD**:
   - Automated testing
   - Build automation
   - Deployment pipeline
   - Version management

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [BLoC Library](https://bloclibrary.dev/)
- [GetIt Documentation](https://pub.dev/packages/get_it)
- [Go Router](https://pub.dev/packages/go_router)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

## Support

For questions or issues, contact the development team.
