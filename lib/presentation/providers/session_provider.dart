import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider for session state recovery
final sessionProvider = StateNotifierProvider<SessionNotifier, SessionState>((ref) {
  return SessionNotifier();
});

class SessionState {
  final String? lastDocumentPath;
  final int? lastPage;
  final DateTime? lastOpened;
  
  const SessionState({
    this.lastDocumentPath,
    this.lastPage,
    this.lastOpened,
  });
  
  SessionState copyWith({
    String? lastDocumentPath,
    int? lastPage,
    DateTime? lastOpened,
  }) {
    return SessionState(
      lastDocumentPath: lastDocumentPath ?? this.lastDocumentPath,
      lastPage: lastPage ?? this.lastPage,
      lastOpened: lastOpened ?? this.lastOpened,
    );
  }
}

class SessionNotifier extends StateNotifier<SessionState> {
  SessionNotifier() : super(const SessionState()) {
    _loadSession();
  }
  
  static const String _lastDocumentKey = 'last_document_path';
  static const String _lastPageKey = 'last_page';
  static const String _lastOpenedKey = 'last_opened';
  
  Future<void> _loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final path = prefs.getString(_lastDocumentKey);
      final page = prefs.getInt(_lastPageKey);
      final openedString = prefs.getString(_lastOpenedKey);
      
      state = SessionState(
        lastDocumentPath: path,
        lastPage: page,
        lastOpened: openedString != null ? DateTime.parse(openedString) : null,
      );
    } catch (e) {
      // Silently fail - session recovery is optional
    }
  }
  
  Future<void> saveSession(String documentPath, int page) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastDocumentKey, documentPath);
      await prefs.setInt(_lastPageKey, page);
      await prefs.setString(_lastOpenedKey, DateTime.now().toIso8601String());
      
      state = SessionState(
        lastDocumentPath: documentPath,
        lastPage: page,
        lastOpened: DateTime.now(),
      );
    } catch (e) {
      // Silently fail
    }
  }
  
  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_lastDocumentKey);
      await prefs.remove(_lastPageKey);
      await prefs.remove(_lastOpenedKey);
      
      state = const SessionState();
    } catch (e) {
      // Silently fail
    }
  }
}

/// Provider for app settings
final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

class AppSettings {
  final bool darkMode;
  final bool autoSave;
  final double defaultZoom;
  final bool hapticFeedback;
  final bool soundEffects;
  
  const AppSettings({
    this.darkMode = false,
    this.autoSave = true,
    this.defaultZoom = 1.0,
    this.hapticFeedback = true,
    this.soundEffects = false,
  });
  
  AppSettings copyWith({
    bool? darkMode,
    bool? autoSave,
    double? defaultZoom,
    bool? hapticFeedback,
    bool? soundEffects,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      autoSave: autoSave ?? this.autoSave,
      defaultZoom: defaultZoom ?? this.defaultZoom,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      soundEffects: soundEffects ?? this.soundEffects,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings()) {
    _loadSettings();
  }
  
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = AppSettings(
        darkMode: prefs.getBool('dark_mode') ?? false,
        autoSave: prefs.getBool('auto_save') ?? true,
        defaultZoom: prefs.getDouble('default_zoom') ?? 1.0,
        hapticFeedback: prefs.getBool('haptic_feedback') ?? true,
        soundEffects: prefs.getBool('sound_effects') ?? false,
      );
    } catch (e) {
      // Use defaults
    }
  }
  
  Future<void> toggleDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', !state.darkMode);
    state = state.copyWith(darkMode: !state.darkMode);
  }
  
  Future<void> setAutoSave(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_save', value);
    state = state.copyWith(autoSave: value);
  }
  
  Future<void> setHapticFeedback(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('haptic_feedback', value);
    state = state.copyWith(hapticFeedback: value);
  }
}
