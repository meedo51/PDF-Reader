import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

import '../../domain/entities/entities.dart';
import '../providers/pdf_provider.dart';
import '../providers/session_provider.dart';
import 'database_service.dart';

/// Provider for file operations
final fileOperationsProvider = Provider<FileOperationsService>((ref) {
  return FileOperationsService(ref);
});

class FileOperationsService {
  final Ref ref;
  
  FileOperationsService(this.ref);
  
  /// Pick a PDF file from device storage
  Future<PdfDocument?> pickPdfFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );
      
      if (result == null || result.files.isEmpty) {
        return null;
      }
      
      final file = result.files.first;
      final filePath = file.path;
      
      if (filePath == null) {
        ref.read(errorMessageProvider.notifier).state = 'Unable to access file';
        return null;
      }
      
      // Create document entity
      final document = PdfDocument(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        path: filePath,
        name: file.name,
        dateAdded: DateTime.now(),
      );
      
      return document;
    } catch (e) {
      ref.read(errorMessageProvider.notifier).state = 'Error picking file: $e';
      return null;
    }
  }
  
  /// Import PDF from another app (share intent)
  Future<PdfDocument?> importFromShare(String filePath) async {
    try {
      final fileName = path.basename(filePath);
      
      // Copy to app directory
      final appDir = await getApplicationDocumentsDirectory();
      final pdfsDir = Directory('${appDir.path}/pdfs');
      
      if (!await pdfsDir.exists()) {
        await pdfsDir.create(recursive: true);
      }
      
      final destPath = '${pdfsDir.path}/$fileName';
      final file = File(filePath);
      await file.copy(destPath);
      
      final document = PdfDocument(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        path: destPath,
        name: fileName,
        dateAdded: DateTime.now(),
      );
      
      return document;
    } catch (e) {
      ref.read(errorMessageProvider.notifier).state = 'Error importing file: $e';
      return null;
    }
  }
  
  /// Open recent document
  Future<PdfDocument?> openRecentDocument(String documentId) async {
    try {
      final dbService = ref.read(databaseServiceProvider);
      final document = await dbService.getDocument(documentId);
      return document;
    } catch (e) {
      ref.read(errorMessageProvider.notifier).state = 'Error opening document: $e';
      return null;
    }
  }
  
  /// Get all recent documents
  Future<List<PdfDocument>> getRecentDocuments() async {
    try {
      final dbService = ref.read(databaseServiceProvider);
      return await dbService.getAllDocuments();
    } catch (e) {
      return [];
    }
  }
  
  /// Delete document and associated annotations/bookmarks
  Future<bool> deleteDocument(String documentId) async {
    try {
      final dbService = ref.read(databaseServiceProvider);
      
      // Delete annotations
      final annotations = ref.read(annotationsProvider);
      for (final annotation in annotations) {
        if (annotation.documentId == documentId) {
          ref.read(annotationsProvider.notifier).deleteAnnotation(annotation.id);
        }
      }
      
      // Delete bookmarks
      final bookmarks = ref.read(bookmarksProvider);
      for (final bookmark in bookmarks) {
        if (bookmark.documentId == documentId) {
          ref.read(bookmarksProvider.notifier).deleteBookmark(bookmark.id);
        }
      }
      
      // Delete from database
      await dbService.deleteDocument(documentId);
      
      return true;
    } catch (e) {
      ref.read(errorMessageProvider.notifier).state = 'Error deleting document: $e';
      return false;
    }
  }
}
