import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:pdf_studio/domain/entities/entities.dart';

void main() {
  group('PdfDocument Entity Tests', () {
    test('should create PdfDocument with required fields', () {
      final document = PdfDocument(
        id: 'test-id',
        path: '/path/to/file.pdf',
        name: 'Test Document.pdf',
        dateAdded: DateTime(2024, 1, 1),
      );
      
      expect(document.id, 'test-id');
      expect(document.path, '/path/to/file.pdf');
      expect(document.name, 'Test Document.pdf');
      expect(document.totalPages, 0);
      expect(document.dateAdded, DateTime(2024, 1, 1));
    });
    
    test('should create PdfDocument with all fields', () {
      final document = PdfDocument(
        id: 'test-id',
        path: '/path/to/file.pdf',
        name: 'Test Document.pdf',
        totalPages: 100,
        dateAdded: DateTime(2024, 1, 1),
        lastOpened: DateTime(2024, 1, 2),
        lastPage: 50,
      );
      
      expect(document.totalPages, 100);
      expect(document.lastPage, 50);
      expect(document.lastOpened, DateTime(2024, 1, 2));
    });
    
    test('should copy PdfDocument with updated fields', () {
      final original = PdfDocument(
        id: 'test-id',
        path: '/path/to/file.pdf',
        name: 'Test Document.pdf',
        dateAdded: DateTime(2024, 1, 1),
      );
      
      final updated = original.copyWith(
        totalPages: 100,
        lastPage: 50,
        lastOpened: DateTime(2024, 1, 2),
      );
      
      expect(updated.id, original.id);
      expect(updated.path, original.path);
      expect(updated.name, original.name);
      expect(updated.totalPages, 100);
      expect(updated.lastPage, 50);
    });
    
    test('should compare PdfDocuments for equality', () {
      final doc1 = PdfDocument(
        id: 'test-id',
        path: '/path/to/file.pdf',
        name: 'Test Document.pdf',
        dateAdded: DateTime(2024, 1, 1),
      );
      
      final doc2 = PdfDocument(
        id: 'test-id',
        path: '/path/to/file.pdf',
        name: 'Test Document.pdf',
        dateAdded: DateTime(2024, 1, 1),
      );
      
      expect(doc1, equals(doc2));
    });
  });
  
  group('Annotation Entity Tests', () {
    test('should create Annotation with required fields', () {
      final annotation = Annotation(
        id: 'annotation-id',
        documentId: 'doc-id',
        pageNumber: 1,
        type: AnnotationType.pen,
        color: Colors.blue,
        strokeWidth: 2.0,
        createdAt: DateTime(2024, 1, 1),
      );
      
      expect(annotation.id, 'annotation-id');
      expect(annotation.documentId, 'doc-id');
      expect(annotation.pageNumber, 1);
      expect(annotation.type, AnnotationType.pen);
      expect(annotation.color, Colors.blue);
      expect(annotation.strokeWidth, 2.0);
    });
    
    test('should create Annotation with points', () {
      final points = [Offset(10, 20), Offset(30, 40)];
      final annotation = Annotation(
        id: 'annotation-id',
        documentId: 'doc-id',
        pageNumber: 1,
        type: AnnotationType.pen,
        color: Colors.blue,
        strokeWidth: 2.0,
        points: points,
        createdAt: DateTime(2024, 1, 1),
      );
      
      expect(annotation.points.length, 2);
      expect(annotation.points.first, Offset(10, 20));
    });
    
    test('should create sticky note annotation with position and note', () {
      final annotation = Annotation(
        id: 'note-id',
        documentId: 'doc-id',
        pageNumber: 5,
        type: AnnotationType.stickyNote,
        color: Colors.yellow,
        strokeWidth: 0,
        position: Offset(100, 200),
        size: Size(200, 150),
        note: 'Important reminder!',
        createdAt: DateTime(2024, 1, 1),
      );
      
      expect(annotation.type, AnnotationType.stickyNote);
      expect(annotation.position, Offset(100, 200));
      expect(annotation.size, Size(200, 150));
      expect(annotation.note, 'Important reminder!');
    });
  });
  
  group('Bookmark Entity Tests', () {
    test('should create Bookmark with required fields', () {
      final bookmark = Bookmark(
        id: 'bookmark-id',
        documentId: 'doc-id',
        pageNumber: 10,
        title: 'Chapter 1',
        createdAt: DateTime(2024, 1, 1),
      );
      
      expect(bookmark.id, 'bookmark-id');
      expect(bookmark.documentId, 'doc-id');
      expect(bookmark.pageNumber, 10);
      expect(bookmark.title, 'Chapter 1');
    });
    
    test('should create Bookmark with thumbnail', () {
      final bookmark = Bookmark(
        id: 'bookmark-id',
        documentId: 'doc-id',
        pageNumber: 10,
        title: 'Chapter 1',
        thumbnailPath: '/path/to/thumbnail.png',
        createdAt: DateTime(2024, 1, 1),
      );
      
      expect(bookmark.thumbnailPath, '/path/to/thumbnail.png');
    });
  });
  
  group('ToolSettings Entity Tests', () {
    test('should create ToolSettings with defaults', () {
      const settings = ToolSettings();
      
      expect(settings.color, Colors.blue);
      expect(settings.strokeWidth, 2.0);
      expect(settings.opacity, 1.0);
    });
    
    test('should create ToolSettings with custom values', () {
      const settings = ToolSettings(
        color: Colors.red,
        strokeWidth: 5.0,
        opacity: 0.5,
      );
      
      expect(settings.color, Colors.red);
      expect(settings.strokeWidth, 5.0);
      expect(settings.opacity, 0.5);
    });
    
    test('should copy ToolSettings with updated values', () {
      const original = ToolSettings();
      final updated = original.copyWith(
        color: Colors.green,
        strokeWidth: 3.0,
      );
      
      expect(updated.color, Colors.green);
      expect(updated.strokeWidth, 3.0);
      expect(updated.opacity, 1.0); // unchanged
    });
  });
}
