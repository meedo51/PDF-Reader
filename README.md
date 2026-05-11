# PDF Studio - Premium PDF Reader & Annotation Studio

A beautiful, production-ready cross-platform PDF reader and annotation application built with Flutter. Features glassmorphism design, smooth animations, and offline-first architecture.

![Platform Support](https://img.shields.io/badge/platform-iOS%20%7C%20Android%20%7C%20Windows%20%7C%20macOS%20%7C%20Linux-blue)
![Flutter Version](https://img.shields.io/badge/Flutter-3.16+-02569B?logo=flutter)
![Dart Version](https://img.shields.io/badge/Dart-3.0+-02569B?logo=dart)

## ✨ Features

### Core Features
- 📄 **PDF File Picker** - Import from local storage or other apps
- 📖 **High-Fidelity Rendering** - Pinch-to-zoom, smooth page navigation
- 🔍 **Text Search** - Find text with highlighting and result navigation
- ✏️ **Drawing Tools** - Pen, highlighter with color/thickness controls
- 🔷 **Shape Annotations** - Rectangle, circle, arrow, line
- 📝 **Sticky Notes** - Attach notes to specific pages/positions
- 🔖 **Bookmark System** - Custom names with thumbnails
- 📑 **Annotation Layers** - Toggle visibility, lock, delete
- ↩️ **Undo/Redo** - Full history for all annotation actions
- 💾 **Auto-Save** - All annotations persist automatically
- 🔄 **Session Recovery** - Restore last opened PDF and state

### Premium Design
- 🎨 **Glassmorphism UI** - Frosted glass effects with BackdropFilter
- 🌈 **Dynamic Gradients** - Beautiful purple-indigo accent colors
- 🌓 **Dark/Light Modes** - Adapts to system theme
- 📱 **Responsive Layout** - Mobile, tablet, and desktop support
- ✨ **Smooth Animations** - 60fps transitions and micro-interactions
- 📲 **Haptic Feedback** - Tactile response on interactions

## 🎯 Design Highlights

### Color Scheme

**Light Mode:**
- Primary: `#6366F1` (Indigo 500)
- Secondary: `#8B5CF6` (Purple 500)
- Surface: `#FFFFFF`
- Background: `#F8F9FA`

**Dark Mode:**
- Primary: `#818CF8` (Indigo 400)
- Secondary: `#A78BFA` (Purple 400)
- Surface: `#1F2937`
- Background: `#0A0A0A`

### Typography
- **Display**: Poppins (headings)
- **Body**: Inter (text content)
- Responsive scaling with proper line heights

### Key UI Components
1. **Animated Tool Wheel** - Circular menu expanding from FAB
2. **Glass Panels** - Frosted glass side panels and overlays
3. **HSL Color Picker** - Beautiful circular color selection
4. **Shimmer Placeholders** - Loading states with skeleton screens
5. **Gradient App Bars** - Dynamic header backgrounds

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.16 or higher
- Dart 3.0 or higher
- Xcode (for iOS development)
- Android Studio (for Android development)

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd pdf_studio
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Add font assets** (optional but recommended)
   - Download Poppins and Inter fonts from Google Fonts
   - Place `.ttf` files in `assets/fonts/` directory

4. **Run the app**
```bash
flutter run
```

### Platform-Specific Setup

#### Android
Update `android/app/build.gradle`:
```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

Add permissions to `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE"/>
```

#### iOS
Update `ios/Runner/Info.plist`:
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs access to your photo library to open PDFs</string>
<key>NSDocumentsFolderUsageDescription</key>
<string>This app needs access to documents to save PDFs</string>
<key>UIFileSharingEnabled</key>
<true/>
<key>LSSupportsOpeningDocumentsInPlace</key>
<true/>
```

#### Desktop (Windows/macOS/Linux)
No additional setup required. The app supports all desktop platforms out of the box.

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/      # App-wide constants
│   ├── errors/         # Error handling classes
│   ├── theme/          # Theme configuration
│   └── utils/          # Utility functions
├── data/
│   ├── datasources/    # Local/remote data sources
│   ├── models/         # Data models
│   └── repositories/   # Repository implementations
├── domain/
│   ├── entities/       # Business entities
│   ├── repositories/   # Repository interfaces
│   └── usecases/       # Business logic use cases
├── presentation/
│   ├── providers/      # Riverpod state management
│   ├── screens/        # Screen widgets
│   └── widgets/        # Reusable widgets
└── main.dart           # App entry point
```

## 🧪 Testing

Run tests with:
```bash
# Unit tests
flutter test test/unit/

# Widget tests
flutter test test/widget/

# Integration tests
flutter test test/integration/

# All tests
flutter test
```

## 📦 Dependencies

### Production
- `riverpod` & `flutter_riverpod` - State management
- `syncfusion_flutter_pdfviewer` - PDF rendering
- `sqflite` - Local database
- `shared_preferences` - Persistent settings
- `file_picker` - File selection
- `google_fonts` - Typography
- `shimmer` - Loading placeholders
- `uuid` - Unique ID generation

### Development
- `flutter_test` - Testing framework
- `mockito` - Mocking for tests
- `build_runner` - Code generation
- `riverpod_generator` - Riverpod code gen

## 🎨 Customization

### Changing Colors
Edit `lib/core/theme/app_theme.dart`:
```dart
class AppColors {
  static const Color primaryLight = Color(0xFF6366F1); // Change here
  static const Color secondaryLight = Color(0xFF8B5CF6);
  // ...
}
```

### Adding New Tools
Extend `ToolItem` class in `lib/presentation/widgets/glass_widgets.dart`:
```dart
static const myTool = ToolItem(
  icon: Icons.my_icon,
  label: 'My Tool',
  gradientColors: [Colors.blue, Colors.green],
  id: 'my_tool',
);
```

## 🔧 Architecture

The app follows **Clean Architecture** principles:

- **Presentation Layer**: UI components, state management (Riverpod)
- **Domain Layer**: Business logic, entities, repository interfaces
- **Data Layer**: Database, file operations, repository implementations

### State Management
Uses **Riverpod** for reactive state management with:
- Providers for app state
- Notifiers for complex state logic
- Auto-disposal of resources

### Data Persistence
- **SQLite** (via sqflite) for annotations, bookmarks, documents
- **SharedPreferences** for app settings and session data
- Offline-first approach with auto-save

## 📸 Screenshots

### Home Screen
- Gradient app bar with logo
- Quick action buttons
- Recent documents list with glass cards

### PDF Viewer
- Clean viewer with minimal chrome
- Animated tool wheel
- Collapsible side panels (desktop)
- Bottom toolbar (mobile)

### Annotations
- Color picker with HSL wheel
- Shape selector
- Swipe-to-delete annotations
- Bookmark grid view

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- SyncFusion for the excellent PDF viewer component
- Flutter team for the amazing framework
- Google Fonts for beautiful typography
- Riverpod community for state management excellence

## 📞 Support

For issues and questions:
- Create an issue on GitHub
- Email: support@pdfstudio.app

---

**Built with ❤️ using Flutter**
