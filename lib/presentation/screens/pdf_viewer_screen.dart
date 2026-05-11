import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/entities.dart';
import '../providers/pdf_provider.dart';
import '../widgets/glass_widgets.dart';
import '../../data/datasources/database_service.dart';

/// Main PDF Viewer Screen
class PdfViewerScreen extends ConsumerStatefulWidget {
  final PdfDocument document;
  
  const PdfViewerScreen({
    Key? key,
    required this.document,
  }) : super(key: key);
  
  @override
  ConsumerState<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends ConsumerState<PdfViewerScreen> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  bool _isToolWheelOpen = false;
  
  @override
  void initState() {
    super.initState();
    _loadDocument();
  }
  
  Future<void> _loadDocument() async {
    ref.read(isLoadingProvider.notifier).state = true;
    
    // Set current document
    ref.read(pdfDocumentProvider.notifier).setDocument(widget.document);
    
    // Load existing annotations
    final dbService = ref.read(databaseServiceProvider);
    final annotations = await dbService.getAnnotationsForDocument(widget.document.id);
    ref.read(annotationsProvider.notifier).clearAnnotations();
    for (final annotation in annotations) {
      ref.read(annotationsProvider.notifier).addAnnotation(annotation);
    }
    
    // Load existing bookmarks
    final bookmarks = await dbService.getBookmarksForDocument(widget.document.id);
    ref.read(bookmarksProvider.notifier).clearBookmarks();
    for (final bookmark in bookmarks) {
      ref.read(bookmarksProvider.notifier).addBookmark(bookmark);
    }
    
    ref.read(isLoadingProvider.notifier).state = false;
    
    // Navigate to last page if available
    if (widget.document.lastPage != null && widget.document.lastPage! > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pdfViewerKey.currentState?.jumpToPage(widget.document.lastPage!);
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    
    return Scaffold(
      body: Stack(
        children: [
          // PDF Viewer
          Positioned.fill(
            child: SfPdfViewer.file(
              File(widget.document.path),
              key: _pdfViewerKey,
              onDocumentLoaded: (details) {
                ref.read(pdfDocumentProvider.notifier).setDocument(
                  widget.document.copyWith(totalPages: details.pageCount),
                );
              },
              onPageChanged: (details) {
                ref.read(currentPageProvider.notifier).state = details.newPageNumber;
                ref.read(pdfDocumentProvider.notifier).updateLastPage(details.newPageNumber);
                
                // Auto-save session
                ref.read(sessionProvider.notifier).saveSession(
                  widget.document.path,
                  details.newPageNumber,
                );
              },
              onZoomChanged: (details) {
                ref.read(zoomLevelProvider.notifier).state = details.zoomFactor;
              },
            ),
          ),
          
          // Loading overlay
          Consumer(builder: (context, ref, _) {
            if (!ref.watch(isLoadingProvider)) return SizedBox.shrink();
            
            return Container(
              color: isDark ? Colors.black54 : Colors.white54,
              child: Center(
                child: GlassPanel(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading PDF...',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          
          // Top app bar
          _buildAppBar(),
          
          // Bottom toolbar (mobile) or side panels (desktop)
          if (width < 1200)
            _buildBottomToolbar()
          else
            ..._buildSidePanels(),
          
          // Tool wheel FAB
          Positioned(
            right: 20,
            bottom: width < 1200 ? 80 : 20,
            child: AnimatedToolWheel(
              isOpen: _isToolWheelOpen,
              onToggle: () {
                setState(() => _isToolWheelOpen = !_isToolWheelOpen);
                HapticFeedback.lightImpact();
              },
              onToolSelected: (tool) {
                _selectTool(tool);
                setState(() => _isToolWheelOpen = false);
              },
              tools: const [
                ToolItem.pen,
                ToolItem.highlighter,
                ToolItem.eraser,
                ToolItem.shape,
                ToolItem.note,
                ToolItem.bookmark,
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAppBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: GlassPanel(
        borderRadius: 0,
        blurSigmaX: 20,
        blurSigmaY: 20,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Back',
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.document.name,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Consumer(builder: (context, ref, _) {
                        final currentPage = ref.watch(currentPageProvider);
                        final document = ref.watch(pdfDocumentProvider);
                        return Text(
                          'Page $currentPage of ${document?.totalPages ?? "?"}',
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      }),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _showSearchOverlay,
                  tooltip: 'Search',
                ),
                IconButton(
                  icon: ValueListenableBuilder(
                    valueListenable: ValueListenableBuilder<bool>(
                      builder: (context, value, _) => Icon(
                        value ? Icons.bookmark : Icons.bookmark_border,
                      ),
                      valueListenable: ValueNotifier<bool>(false), // Simplified
                    ),
                    builder: (context, _, child) => const Icon(Icons.bookmark_border),
                  ),
                  onPressed: _addBookmark,
                  tooltip: 'Add Bookmark',
                ),
                PopupMenuButton<String>(
                  onSelected: _handleMenuAction,
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'zoom_in', child: Text('Zoom In')),
                    const PopupMenuItem(value: 'zoom_out', child: Text('Zoom Out')),
                    const PopupMenuItem(value: 'fit_width', child: Text('Fit Width')),
                    const PopupMenuItem(value: 'fit_page', child: Text('Fit Page')),
                    const PopupMenuDivider(),
                    const PopupMenuItem(value: 'settings', child: Text('Settings')),
                    const PopupMenuItem(value: 'share', child: Text('Share')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildBottomToolbar() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: GlassPanel(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ToolbarButton(
                  icon: Icons.list,
                  label: 'Pages',
                  onTap: _showPageNavigator,
                ),
                _ToolbarButton(
                  icon: Icons.bookmark_border,
                  label: 'Bookmarks',
                  onTap: _showBookmarksPanel,
                ),
                _ToolbarButton(
                  icon: Icons.edit,
                  label: 'Annotate',
                  onTap: () => setState(() => _isToolWheelOpen = !_isToolWheelOpen),
                ),
                _ToolbarButton(
                  icon: Icons.notes,
                  label: 'Notes',
                  onTap: _showNotesPanel,
                ),
                _ToolbarButton(
                  icon: Icons.settings,
                  label: 'Settings',
                  onTap: _showSettings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  List<Widget> _buildSidePanels() {
    return [
      // Left panel - Bookmarks & Pages
      Consumer(builder: (context, ref, _) {
        if (!ref.watch(leftPanelVisibleProvider)) return SizedBox.shrink();
        
        return Positioned(
          left: 0,
          top: 60,
          bottom: 0,
          child: GlassPanel(
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(24)),
            child: SizedBox(
              width: 280,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Bookmarks',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Expanded(
                    child: _buildBookmarksList(),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
      
      // Right panel - Annotations
      Consumer(builder: (context, ref, _) {
        if (!ref.watch(rightPanelVisibleProvider)) return SizedBox.shrink();
        
        return Positioned(
          right: 0,
          top: 60,
          bottom: 0,
          child: GlassPanel(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(24)),
            child: SizedBox(
              width: 280,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Annotations',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Expanded(
                    child: _buildAnnotationsList(),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    ];
  }
  
  Widget _buildBookmarksList() {
    return Consumer(builder: (context, ref, _) {
      final bookmarks = ref.watch(bookmarksProvider);
      
      if (bookmarks.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.bookmark_outline,
                size: 64,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No bookmarks yet',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        );
      }
      
      return ListView.builder(
        itemCount: bookmarks.length,
        itemBuilder: (context, index) {
          final bookmark = bookmarks[index];
          return ListTile(
            leading: const Icon(Icons.bookmark),
            title: Text(bookmark.title),
            subtitle: Text('Page ${bookmark.pageNumber}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteBookmark(bookmark.id),
            ),
            onTap: () {
              _pdfViewerKey.currentState?.jumpToPage(bookmark.pageNumber);
            },
          );
        },
      );
    });
  }
  
  Widget _buildAnnotationsList() {
    return Consumer(builder: (context, ref, _) {
      final annotations = ref.watch(annotationsProvider);
      final currentPage = ref.watch(currentPageProvider);
      final pageAnnotations = annotations.where((a) => a.pageNumber == currentPage).toList();
      
      if (pageAnnotations.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.edit_note,
                size: 64,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No annotations on this page',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        );
      }
      
      return ListView.builder(
        itemCount: pageAnnotations.length,
        itemBuilder: (context, index) {
          final annotation = pageAnnotations[index];
          return Dismissible(
            key: Key(annotation.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => _deleteAnnotation(annotation.id),
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                leading: _getAnnotationIcon(annotation.type),
                title: Text(_getAnnotationTypeLabel(annotation.type)),
                subtitle: Text(
                  annotation.note ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: annotation.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }
  
  void _selectTool(ToolItem tool) {
    HapticFeedback.mediumImpact();
    
    switch (tool.id) {
      case 'pen':
        ref.read(selectedToolProvider.notifier).state = AnnotationType.pen;
        _showToast('Pen tool selected');
        break;
      case 'highlighter':
        ref.read(selectedToolProvider.notifier).state = AnnotationType.highlighter;
        _showToast('Highlighter selected');
        break;
      case 'eraser':
        ref.read(selectedToolProvider.notifier).state = AnnotationType.eraser;
        _showToast('Eraser selected');
        break;
      case 'shape':
        _showShapeSelector();
        break;
      case 'note':
        _addStickyNote();
        break;
      case 'bookmark':
        _addBookmark();
        break;
    }
  }
  
  void _addBookmark() async {
    final currentPage = ref.read(currentPageProvider);
    final document = ref.read(pdfDocumentProvider);
    
    if (document == null) return;
    
    final bookmark = Bookmark(
      id: const Uuid().v4(),
      documentId: document.id,
      pageNumber: currentPage,
      title: 'Page $currentPage',
      createdAt: DateTime.now(),
    );
    
    ref.read(bookmarksProvider.notifier).addBookmark(bookmark);
    
    // Save to database
    final dbService = ref.read(databaseServiceProvider);
    await dbService.saveBookmark(bookmark);
    
    _showToast('Bookmark added');
    HapticFeedback.lightImpact();
  }
  
  void _deleteBookmark(String id) async {
    ref.read(bookmarksProvider.notifier).deleteBookmark(id);
    
    final dbService = ref.read(databaseServiceProvider);
    await dbService.deleteBookmark(id);
    
    _showToast('Bookmark removed');
  }
  
  void _deleteAnnotation(String id) async {
    ref.read(annotationsProvider.notifier).deleteAnnotation(id);
    
    final dbService = ref.read(databaseServiceProvider);
    await dbService.deleteAnnotation(id);
    
    _showToast('Annotation deleted');
  }
  
  void _addStickyNote() {
    // Show dialog to enter note text
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Note'),
        content: TextField(
          decoration: const InputDecoration(
            hintText: 'Enter your note...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Save note logic here
              Navigator.pop(context);
              _showToast('Note added');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
  
  void _showSearchOverlay() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search in document...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => Navigator.pop(context),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  // Search logic here
                  ref.read(searchQueryProvider.notifier).state = value;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _showPageNavigator() {
    final document = ref.read(pdfDocumentProvider);
    if (document == null) return;
    
    showModalBottomSheet(
      context: context,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: document.totalPages,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                _pdfViewerKey.currentState?.jumpToPage(index + 1);
                Navigator.pop(context);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Text('${index + 1}'),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      child: Text(
                        '${index + 1}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
  
  void _showBookmarksPanel() {
    ref.read(leftPanelVisibleProvider.notifier).state = 
      !ref.read(leftPanelVisibleProvider);
  }
  
  void _showNotesPanel() {
    ref.read(rightPanelVisibleProvider.notifier).state = 
      !ref.read(rightPanelVisibleProvider);
  }
  
  void _showSettings() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: const Text('Use dark theme'),
              value: Theme.of(context).brightness == Brightness.dark,
              onChanged: (value) {
                ref.read(settingsProvider.notifier).toggleDarkMode();
              },
            ),
            SwitchListTile(
              title: const Text('Haptic Feedback'),
              subtitle: const Text('Vibrate on interactions'),
              value: ref.read(settingsProvider).hapticFeedback,
              onChanged: (value) {
                ref.read(settingsProvider.notifier).setHapticFeedback(value);
              },
            ),
          ],
        ),
      ),
    );
  }
  
  void _showShapeSelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Shape',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _ShapeOption(icon: Icons.rectangle, label: 'Rectangle', type: AnnotationType.rectangle),
                _ShapeOption(icon: Icons.circle, label: 'Circle', type: AnnotationType.circle),
                _ShapeOption(icon: Icons.arrow_forward, label: 'Arrow', type: AnnotationType.arrow),
                _ShapeOption(icon: Icons.remove, label: 'Line', type: AnnotationType.line),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  void _handleMenuAction(String action) {
    switch (action) {
      case 'zoom_in':
        _pdfViewerKey.currentState?.zoomIn();
        break;
      case 'zoom_out':
        _pdfViewerKey.currentState?.zoomOut();
        break;
      case 'fit_width':
        _pdfViewerKey.currentState?.zoomLevel = PdfZoomLevel.fitWidth;
        break;
      case 'fit_page':
        _pdfViewerKey.currentState?.zoomLevel = PdfZoomLevel.fitPage;
        break;
      case 'settings':
        _showSettings();
        break;
      case 'share':
        _shareDocument();
        break;
    }
  }
  
  void _shareDocument() {
    // Share logic using share_plus package
    _showToast('Share functionality coming soon');
  }
  
  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  Widget _getAnnotationIcon(AnnotationType type) {
    switch (type) {
      case AnnotationType.pen:
        return const Icon(Icons.edit, size: 20);
      case AnnotationType.highlighter:
        return const Icon(Icons.highlight, size: 20);
      case AnnotationType.eraser:
        return const Icon(Icons.auto_fix_normal, size: 20);
      case AnnotationType.rectangle:
        return const Icon(Icons.rectangle, size: 20);
      case AnnotationType.circle:
        return const Icon(Icons.circle, size: 20);
      case AnnotationType.arrow:
        return const Icon(Icons.arrow_forward, size: 20);
      case AnnotationType.line:
        return const Icon(Icons.remove, size: 20);
      case AnnotationType.stickyNote:
        return const Icon(Icons.sticky_note_2, size: 20);
    }
  }
  
  String _getAnnotationTypeLabel(AnnotationType type) {
    switch (type) {
      case AnnotationType.pen:
        return 'Pen';
      case AnnotationType.highlighter:
        return 'Highlight';
      case AnnotationType.eraser:
        return 'Eraser';
      case AnnotationType.rectangle:
        return 'Rectangle';
      case AnnotationType.circle:
        return 'Circle';
      case AnnotationType.arrow:
        return 'Arrow';
      case AnnotationType.line:
        return 'Line';
      case AnnotationType.stickyNote:
        return 'Note';
    }
  }
}

class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  
  const _ToolbarButton({
    Key? key,
    required this.icon,
    required this.label,
    required this.onTap,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShapeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final AnnotationType type;
  
  const _ShapeOption({
    Key? key,
    required this.icon,
    required this.label,
    required this.type,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ref.read(selectedToolProvider.notifier).state = type;
        Navigator.pop(context);
        HapticFeedback.lightImpact();
      },
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.primaryGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.getShadows(2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
