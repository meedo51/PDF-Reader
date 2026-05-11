import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/material.dart';

import '../../domain/entities/entities.dart';

/// Provider for database service
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

class DatabaseService {
  static Database? _database;
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = path.join(dbPath, 'pdf_studio.db');
    
    return await openDatabase(
      fullPath,
      version: 1,
      onCreate: _onCreate,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    // Documents table
    await db.execute('''
      CREATE TABLE documents (
        id TEXT PRIMARY KEY,
        path TEXT NOT NULL,
        name TEXT NOT NULL,
        total_pages INTEGER DEFAULT 0,
        date_added TEXT NOT NULL,
        last_opened TEXT,
        last_page INTEGER
      )
    ''');
    
    // Annotations table
    await db.execute('''
      CREATE TABLE annotations (
        id TEXT PRIMARY KEY,
        document_id TEXT NOT NULL,
        page_number INTEGER NOT NULL,
        type TEXT NOT NULL,
        color INTEGER NOT NULL,
        stroke_width REAL NOT NULL,
        points TEXT,
        position_x REAL,
        position_y REAL,
        size_width REAL,
        size_height REAL,
        note TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE
      )
    ''');
    
    // Bookmarks table
    await db.execute('''
      CREATE TABLE bookmarks (
        id TEXT PRIMARY KEY,
        document_id TEXT NOT NULL,
        page_number INTEGER NOT NULL,
        title TEXT NOT NULL,
        thumbnail_path TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE
      )
    ''');
  }
  
  // Document operations
  Future<void> saveDocument(PdfDocument document) async {
    final db = await database;
    await db.insert(
      'documents',
      {
        'id': document.id,
        'path': document.path,
        'name': document.name,
        'total_pages': document.totalPages,
        'date_added': document.dateAdded.toIso8601String(),
        'last_opened': document.lastOpened?.toIso8601String(),
        'last_page': document.lastPage,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<PdfDocument?> getDocument(String id) async {
    final db = await database;
    final maps = await db.query('documents', where: 'id = ?', whereArgs: [id]);
    
    if (maps.isEmpty) return null;
    
    return _mapToDocument(maps.first);
  }
  
  Future<List<PdfDocument>> getAllDocuments() async {
    final db = await database;
    final maps = await db.query('documents', orderBy: 'last_opened DESC');
    
    return maps.map((map) => _mapToDocument(map)).toList();
  }
  
  Future<void> deleteDocument(String id) async {
    final db = await database;
    await db.delete('documents', where: 'id = ?', whereArgs: [id]);
  }
  
  Future<void> updateDocumentLastPage(String id, int page) async {
    final db = await database;
    await db.update(
      'documents',
      {
        'last_page': page,
        'last_opened': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  // Annotation operations
  Future<void> saveAnnotation(Annotation annotation) async {
    final db = await database;
    final pointsString = annotation.points
        .map((p) => '${p.dx},${p.dy}')
        .join(';');
    
    await db.insert(
      'annotations',
      {
        'id': annotation.id,
        'document_id': annotation.documentId,
        'page_number': annotation.pageNumber,
        'type': annotation.type.name,
        'color': annotation.color.value,
        'stroke_width': annotation.strokeWidth,
        'points': pointsString,
        'position_x': annotation.position?.dx,
        'position_y': annotation.position?.dy,
        'size_width': annotation.size?.width,
        'size_height': annotation.size?.height,
        'note': annotation.note,
        'created_at': annotation.createdAt.toIso8601String(),
        'updated_at': annotation.updatedAt?.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<List<Annotation>> getAnnotationsForDocument(String documentId) async {
    final db = await database;
    final maps = await db.query(
      'annotations',
      where: 'document_id = ?',
      whereArgs: [documentId],
      orderBy: 'created_at ASC',
    );
    
    return maps.map((map) => _mapToAnnotation(map)).toList();
  }
  
  Future<void> deleteAnnotation(String id) async {
    final db = await database;
    await db.delete('annotations', where: 'id = ?', whereArgs: [id]);
  }
  
  // Bookmark operations
  Future<void> saveBookmark(Bookmark bookmark) async {
    final db = await database;
    await db.insert(
      'bookmarks',
      {
        'id': bookmark.id,
        'document_id': bookmark.documentId,
        'page_number': bookmark.pageNumber,
        'title': bookmark.title,
        'thumbnail_path': bookmark.thumbnailPath,
        'created_at': bookmark.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<List<Bookmark>> getBookmarksForDocument(String documentId) async {
    final db = await database;
    final maps = await db.query(
      'bookmarks',
      where: 'document_id = ?',
      whereArgs: [documentId],
      orderBy: 'page_number ASC',
    );
    
    return maps.map((map) => _mapToBookmark(map)).toList();
  }
  
  Future<void> deleteBookmark(String id) async {
    final db = await database;
    await db.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }
  
  // Helper methods
  PdfDocument _mapToDocument(Map<String, dynamic> map) {
    return PdfDocument(
      id: map['id'],
      path: map['path'],
      name: map['name'],
      totalPages: map['total_pages'] ?? 0,
      dateAdded: DateTime.parse(map['date_added']),
      lastOpened: map['last_opened'] != null 
          ? DateTime.parse(map['last_opened']) 
          : null,
      lastPage: map['last_page'],
    );
  }
  
  Annotation _mapToAnnotation(Map<String, dynamic> map) {
    List<Offset> points = [];
    if (map['points'] != null && map['points'].isNotEmpty) {
      points = (map['points'] as String)
          .split(';')
          .map((p) {
            final coords = p.split(',');
            return Offset(double.parse(coords[0]), double.parse(coords[1]));
          })
          .toList();
    }
    
    return Annotation(
      id: map['id'],
      documentId: map['document_id'],
      pageNumber: map['page_number'],
      type: AnnotationType.values.firstWhere((t) => t.name == map['type']),
      color: Color(map['color']),
      strokeWidth: map['stroke_width'],
      points: points,
      position: map['position_x'] != null 
          ? Offset(map['position_x'], map['position_y']) 
          : null,
      size: map['size_width'] != null 
          ? Size(map['size_width'], map['size_height']) 
          : null,
      note: map['note'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: map['updated_at'] != null 
          ? DateTime.parse(map['updated_at']) 
          : null,
    );
  }
  
  Bookmark _mapToBookmark(Map<String, dynamic> map) {
    return Bookmark(
      id: map['id'],
      documentId: map['document_id'],
      pageNumber: map['page_number'],
      title: map['title'],
      thumbnailPath: map['thumbnail_path'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
