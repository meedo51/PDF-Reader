import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/entities.dart';

/// Provider for current PDF document state
final pdfDocumentProvider = StateNotifierProvider<PdfDocumentNotifier, PdfDocument?>((ref) {
  return PdfDocumentNotifier();
});

class PdfDocumentNotifier extends StateNotifier<PdfDocument?> {
  PdfDocumentNotifier() : super(null);
  
  void setDocument(PdfDocument document) {
    state = document;
  }
  
  void updateLastPage(int page) {
    if (state != null) {
      state = state!.copyWith(lastPage: page, lastOpened: DateTime.now());
    }
  }
  
  void clearDocument() {
    state = null;
  }
}

/// Provider for current page number
final currentPageProvider = StateProvider<int>((ref) => 1);

/// Provider for zoom level
final zoomLevelProvider = StateProvider<double>((ref) => 1.0);

/// Provider for selected annotation tool
final selectedToolProvider = StateProvider<AnnotationType>((ref) => AnnotationType.pen);

/// Provider for tool settings
final toolSettingsProvider = StateNotifierProvider<ToolSettingsNotifier, ToolSettings>((ref) {
  return ToolSettingsNotifier();
});

class ToolSettingsNotifier extends StateNotifier<ToolSettings> {
  ToolSettingsNotifier() : super(const ToolSettings());
  
  void setColor(Color color) {
    state = state.copyWith(color: color);
  }
  
  void setStrokeWidth(double width) {
    state = state.copyWith(strokeWidth: width);
  }
  
  void setOpacity(double opacity) {
    state = state.copyWith(opacity: opacity);
  }
  
  void reset() {
    state = const ToolSettings();
  }
}

/// Provider for annotations list
final annotationsProvider = StateNotifierProvider<AnnotationsNotifier, List<Annotation>>((ref) {
  return AnnotationsNotifier();
});

class AnnotationsNotifier extends StateNotifier<List<Annotation>> {
  AnnotationsNotifier() : super([]);
  
  void addAnnotation(Annotation annotation) {
    state = [...state, annotation];
  }
  
  void updateAnnotation(String id, Annotation updated) {
    state = state.map((a) => a.id == id ? updated : a).toList();
  }
  
  void deleteAnnotation(String id) {
    state = state.where((a) => a.id != id).toList();
  }
  
  void clearAnnotations() {
    state = [];
  }
  
  List<Annotation> getForPage(int pageNumber) {
    return state.where((a) => a.pageNumber == pageNumber).toList();
  }
  
  List<Annotation> getForDocument(String documentId) {
    return state.where((a) => a.documentId == documentId).toList();
  }
}

/// Provider for bookmarks
final bookmarksProvider = StateNotifierProvider<BookmarksNotifier, List<Bookmark>>((ref) {
  return BookmarksNotifier();
});

class BookmarksNotifier extends StateNotifier<List<Bookmark>> {
  BookmarksNotifier() : super([]);
  
  void addBookmark(Bookmark bookmark) {
    state = [...state, bookmark];
  }
  
  void deleteBookmark(String id) {
    state = state.where((b) => b.id != id).toList();
  }
  
  void clearBookmarks() {
    state = [];
  }
  
  List<Bookmark> getForDocument(String documentId) {
    return state.where((b) => b.documentId == documentId).toList();
  }
}

/// Provider for search query and results
final searchQueryProvider = StateProvider<String>((ref) => '');
final searchResultsProvider = StateProvider<List<SearchResult>>((ref) => []);
final currentSearchIndexProvider = StateProvider<int>((ref) => -1);

/// Provider for undo/redo history
final undoRedoProvider = StateNotifierProvider<UndoRedoNotifier, UndoRedoState>((ref) {
  return UndoRedoNotifier();
});

class UndoRedoState {
  final List<List<Annotation>> undoStack;
  final List<List<Annotation>> redoStack;
  
  const UndoRedoState({
    this.undoStack = const [],
    this.redoStack = const [],
  });
  
  UndoRedoState copyWith({
    List<List<Annotation>>? undoStack,
    List<List<Annotation>>? redoStack,
  }) {
    return UndoRedoState(
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
    );
  }
}

class UndoRedoNotifier extends StateNotifier<UndoRedoState> {
  UndoRedoNotifier() : super(const UndoRedoState());
  
  void push(List<Annotation> currentState) {
    state = UndoRedoState(
      undoStack: [...state.undoStack, currentState],
      redoStack: [],
    );
  }
  
  List<Annotation>? undo() {
    if (state.undoStack.isEmpty) return null;
    
    final previous = state.undoStack.last;
    final newUndoStack = List<List<Annotation>>.from(state.undoStack)..removeLast();
    
    state = UndoRedoState(
      undoStack: newUndoStack,
      redoStack: [...state.redoStack, previous],
    );
    
    return previous;
  }
  
  List<Annotation>? redo() {
    if (state.redoStack.isEmpty) return null;
    
    final next = state.redoStack.last;
    final newRedoStack = List<List<Annotation>>.from(state.redoStack)..removeLast();
    
    state = UndoRedoState(
      undoStack: [...state.undoStack, next],
      redoStack: newRedoStack,
    );
    
    return next;
  }
  
  void clear() {
    state = const UndoRedoState();
  }
}

/// Provider for side panel visibility
final leftPanelVisibleProvider = StateProvider<bool>((ref) => false);
final rightPanelVisibleProvider = StateProvider<bool>((ref) => false);

/// Provider for tool wheel state
final toolWheelOpenProvider = StateProvider<bool>((ref) => false);

/// Provider for loading state
final isLoadingProvider = StateProvider<bool>((ref) => false);

/// Provider for error messages
final errorMessageProvider = StateProvider<String?>((ref) => null);
