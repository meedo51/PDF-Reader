import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// PDF Document entity
class PdfDocument extends Equatable {
  final String id;
  final String path;
  final String name;
  final int totalPages;
  final DateTime dateAdded;
  final DateTime? lastOpened;
  final int? lastPage;
  
  const PdfDocument({
    required this.id,
    required this.path,
    required this.name,
    this.totalPages = 0,
    required this.dateAdded,
    this.lastOpened,
    this.lastPage,
  });
  
  PdfDocument copyWith({
    String? id,
    String? path,
    String? name,
    int? totalPages,
    DateTime? dateAdded,
    DateTime? lastOpened,
    int? lastPage,
  }) {
    return PdfDocument(
      id: id ?? this.id,
      path: path ?? this.path,
      name: name ?? this.name,
      totalPages: totalPages ?? this.totalPages,
      dateAdded: dateAdded ?? this.dateAdded,
      lastOpened: lastOpened ?? this.lastOpened,
      lastPage: lastPage ?? this.lastPage,
    );
  }
  
  @override
  List<Object?> get props => [id, path, name, totalPages, dateAdded, lastOpened, lastPage];
}

/// Annotation types
enum AnnotationType {
  pen,
  highlighter,
  eraser,
  rectangle,
  circle,
  arrow,
  line,
  stickyNote,
}

/// Annotation entity
class Annotation extends Equatable {
  final String id;
  final String documentId;
  final int pageNumber;
  final AnnotationType type;
  final Color color;
  final double strokeWidth;
  final List<Offset> points;
  final Offset? position;
  final Size? size;
  final String? note;
  final DateTime createdAt;
  final DateTime? updatedAt;
  
  const Annotation({
    required this.id,
    required this.documentId,
    required this.pageNumber,
    required this.type,
    required this.color,
    required this.strokeWidth,
    this.points = const [],
    this.position,
    this.size,
    this.note,
    required this.createdAt,
    this.updatedAt,
  });
  
  Annotation copyWith({
    String? id,
    String? documentId,
    int? pageNumber,
    AnnotationType? type,
    Color? color,
    double? strokeWidth,
    List<Offset>? points,
    Offset? position,
    Size? size,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Annotation(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      pageNumber: pageNumber ?? this.pageNumber,
      type: type ?? this.type,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      points: points ?? this.points,
      position: position ?? this.position,
      size: size ?? this.size,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
  
  @override
  List<Object?> get props => [
    id, documentId, pageNumber, type, color, strokeWidth, 
    points, position, size, note, createdAt, updatedAt,
  ];
}

/// Bookmark entity
class Bookmark extends Equatable {
  final String id;
  final String documentId;
  final int pageNumber;
  final String title;
  final String? thumbnailPath;
  final DateTime createdAt;
  
  const Bookmark({
    required this.id,
    required this.documentId,
    required this.pageNumber,
    required this.title,
    this.thumbnailPath,
    required this.createdAt,
  });
  
  Bookmark copyWith({
    String? id,
    String? documentId,
    int? pageNumber,
    String? title,
    String? thumbnailPath,
    DateTime? createdAt,
  }) {
    return Bookmark(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      pageNumber: pageNumber ?? this.pageNumber,
      title: title ?? this.title,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }
  
  @override
  List<Object?> get props => [id, documentId, pageNumber, title, thumbnailPath, createdAt];
}

/// Search result entity
class SearchResult extends Equatable {
  final int pageNumber;
  final String text;
  final int position;
  final int length;
  
  const SearchResult({
    required this.pageNumber,
    required this.text,
    required this.position,
    required this.length,
  });
  
  @override
  List<Object?> get props => [pageNumber, text, position, length];
}

/// Tool settings for annotations
class ToolSettings extends Equatable {
  final Color color;
  final double strokeWidth;
  final double opacity;
  
  const ToolSettings({
    this.color = Colors.blue,
    this.strokeWidth = 2.0,
    this.opacity = 1.0,
  });
  
  ToolSettings copyWith({
    Color? color,
    double? strokeWidth,
    double? opacity,
  }) {
    return ToolSettings(
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      opacity: opacity ?? this.opacity,
    );
  }
  
  @override
  List<Object?> get props => [color, strokeWidth, opacity];
}
