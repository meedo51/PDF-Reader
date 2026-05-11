# PDF Studio Architecture

## Overview

PDF Studio follows **Clean Architecture** principles with a feature-first organization. This ensures:

- Separation of concerns
- Testability
- Maintainability
- Scalability

## Layer Structure

```
lib/
├── core/                    # Shared across all features
│   ├── constants/          # App-wide constants
│   ├── errors/             # Error classes and handling
│   ├── theme/              # Theme configuration
│   └── utils/              # Utility functions
│
├── data/                    # Data layer
│   ├── datasources/        # Local/remote data sources
│   ├── models/             # Data models (DTOs)
│   └── repositories/       # Repository implementations
│
├── domain/                  # Business logic layer
│   ├── entities/           # Business entities
│   ├── repositories/       # Repository interfaces
│   └── usecases/           # Business use cases
│
└── presentation/            # UI layer
    ├── providers/          # Riverpod state management
    ├── screens/            # Screen widgets
    └── widgets/            # Reusable widgets
```

## Data Flow

```
User Action → Presentation → Domain → Data → Database/API
                ↑                              ↓
                └──────────────────────────────┘
```

## State Management

### Riverpod Providers

1. **Stateless Providers** - For services and utilities
```dart
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});
```

2. **State Providers** - For simple state
```dart
final currentPageProvider = StateProvider<int>((ref) => 1);
```

3. **StateNotifier Providers** - For complex state
```dart
final annotationsProvider = StateNotifierProvider<AnnotationsNotifier, List<Annotation>>((ref) {
  return AnnotationsNotifier();
});
```

## Key Components

### Entities (Domain Layer)

Pure Dart classes representing business objects:
- `PdfDocument` - Represents a PDF file
- `Annotation` - Base class for all annotations
- `Bookmark` - Page bookmark
- `ToolSettings` - Current tool configuration

### Repositories (Data Layer)

Implement data operations:
- `DatabaseService` - SQLite operations
- `FileOperationsService` - File picker and management

### Screens (Presentation Layer)

Full-screen widgets:
- `HomeScreen` - Document list and quick actions
- `PdfViewerScreen` - Main PDF viewing and annotation

### Widgets (Presentation Layer)

Reusable UI components:
- `GlassPanel` - Frosted glass container
- `AnimatedToolWheel` - Circular tool menu
- `HSLColorPicker` - Color selection wheel

## Design Patterns

### Repository Pattern
Abstracts data sources from business logic:
```dart
// Domain defines interface
abstract class DocumentRepository {
  Future<PdfDocument?> getDocument(String id);
  Future<List<PdfDocument>> getAllDocuments();
}

// Data implements
class DocumentRepositoryImpl implements DocumentRepository {
  // Implementation uses DatabaseService
}
```

### Provider Pattern (Riverpod)
Dependency injection and state management:
```dart
// Define provider
final fileOperationsProvider = Provider<FileOperationsService>((ref) {
  return FileOperationsService(ref);
});

// Use in widget
final fileOps = ref.read(fileOperationsProvider);
```

### Observer Pattern
Reactive UI updates through Riverpod:
```dart
// Watch provider changes
Consumer(builder: (context, ref, _) {
  final annotations = ref.watch(annotationsProvider);
  return AnnotationList(annotations: annotations);
})
```

## Testing Strategy

### Unit Tests
Test business logic in isolation:
```dart
test('should create PdfDocument with required fields', () {
  final document = PdfDocument(
    id: 'test-id',
    path: '/path/to/file.pdf',
    name: 'Test Document.pdf',
    dateAdded: DateTime(2024, 1, 1),
  );
  
  expect(document.id, 'test-id');
  expect(document.name, 'Test Document.pdf');
});
```

### Widget Tests
Test UI components:
```dart
testWidgets('GlassPanel renders with child', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: GlassPanel(child: Text('Test')),
    ),
  );
  
  expect(find.text('Test'), findsOneWidget);
});
```

### Integration Tests
Test complete user flows:
```dart
testWidgets('Open PDF → Add Bookmark → Save → Reopen', (tester) async {
  // Full user journey test
});
```

## Performance Optimizations

### Lazy Loading
PDF pages are loaded on-demand:
- Only render visible pages +/- 2
- Dispose off-screen page resources

### Efficient State Updates
- Use `select` to watch specific properties
- Batch related state changes
- Avoid unnecessary rebuilds

### Caching
- Thumbnail cache (max 50 images)
- Database query results
- Font and asset caching

## Security Considerations

### File Access
- Scoped storage on Android 10+
- Sandbox on iOS
- User permission prompts

### Data Storage
- SQLite database in app sandbox
- No sensitive data in SharedPreferences
- Encrypted storage option for premium

## Extension Points

### Adding New Annotation Types
1. Add to `AnnotationType` enum
2. Create renderer in annotation painter
3. Add tool button to `ToolItem`
4. Implement save/load in `DatabaseService`

### Adding New Features
1. Create entity in `domain/entities/`
2. Define repository interface in `domain/repositories/`
3. Implement in `data/repositories/`
4. Create providers in `presentation/providers/`
5. Build UI in `presentation/screens/` or `widgets/`

### Customizing Theme
Edit `lib/core/theme/app_theme.dart`:
```dart
class AppColors {
  static const Color primaryLight = Color(0xFF6366F1); // Change here
  // ...
}
```

## Best Practices

1. **Never import presentation into domain/data layers**
2. **Use entities in domain, models in data**
3. **Keep widgets small and focused**
4. **Write tests alongside code**
5. **Document public APIs**
6. **Follow SOLID principles**

---

This architecture enables building a maintainable, scalable, and testable application while providing an excellent user experience.
