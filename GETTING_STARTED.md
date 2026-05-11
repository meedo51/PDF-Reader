# Getting Started with PDF Studio

## Quick Start Guide

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Add Font Assets (Optional)
Download the following fonts from Google Fonts and place them in `assets/fonts/`:

**Poppins:**
- Poppins-Regular.ttf
- Poppins-Medium.ttf
- Poppins-SemiBold.ttf
- Poppins-Bold.ttf

**Inter:**
- Inter-Regular.ttf
- Inter-Medium.ttf
- Inter-SemiBold.ttf

You can download them from:
- https://fonts.google.com/specimen/Poppins
- https://fonts.google.com/specimen/Inter

### 3. Platform Configuration

#### Android
Edit `android/app/build.gradle`:
```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

#### iOS
Edit `ios/Runner/Info.plist`:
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

### 4. Run the App

#### Mobile
```bash
# Android
flutter run -d android

# iOS
flutter run -d ios
```

#### Desktop
```bash
# Windows
flutter run -d windows

# macOS
flutter run -d macos

# Linux
flutter run -d linux
```

### 5. Build for Production

#### Android APK
```bash
flutter build apk --release
```

#### Android App Bundle
```bash
flutter build appbundle --release
```

#### iOS
```bash
flutter build ios --release
```

#### Desktop
```bash
# Windows
flutter build windows --release

# macOS
flutter build macos --release

# Linux
flutter build linux --release
```

## Testing

```bash
# Run all tests
flutter test

# Run unit tests
flutter test test/unit/

# Run widget tests
flutter test test/widget/

# Run with coverage
flutter test --coverage
```

## Troubleshooting

### Common Issues

1. **Build fails on Android**
   - Ensure `compileSdkVersion` is 34
   - Clean and rebuild: `flutter clean && flutter pub get`

2. **iOS build errors**
   - Update CocoaPods: `cd ios && pod install`
   - Ensure minimum iOS version is 12.0 in `ios/Podfile`

3. **PDF not loading**
   - Check file permissions
   - Verify file path is accessible

4. **Fonts not loading**
   - Ensure font files are in `assets/fonts/`
   - Run `flutter clean` and rebuild

## Next Steps

- Explore the code structure in `lib/`
- Customize colors in `lib/core/theme/app_theme.dart`
- Add new features following the clean architecture pattern
- Write tests for new functionality

## Support

For issues or questions:
1. Check existing GitHub issues
2. Create a new issue with detailed description
3. Review Flutter documentation

Happy coding! 🚀
