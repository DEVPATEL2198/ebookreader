import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/reading_settings.dart';
import '../services/book_service.dart';
import '../services/settings_service.dart';
import 'settings_screen.dart';

class ReaderScreen extends StatefulWidget {
  final Book book;

  const ReaderScreen({super.key, required this.book});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final BookService _bookService = BookService();
  final SettingsService _settingsService = SettingsService();
  final PageController _pageController = PageController();
  
  List<String> _pages = [];
  int _currentPage = 0;
  bool _isLoading = true;
  bool _showControls = false;
  ReadingSettings _settings = const ReadingSettings();

  @override
  void initState() {
    super.initState();
    _loadBook();
    _loadSettings();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings = await _settingsService.getSettings();
    setState(() {
      _settings = settings;
    });
  }

  Future<void> _loadBook() async {
    try {
      final content = await _bookService.readBookContent(widget.book.filePath);
      final pages = _bookService.splitIntoPages(content, widget.book.fileType);
      
      setState(() {
        _pages = pages;
        _currentPage = widget.book.currentPage;
        _isLoading = false;
      });

      // Update total pages if different
      if (widget.book.totalPages != pages.length) {
        widget.book.totalPages = pages.length;
        await _updateProgress();
      }

      // Navigate to current page
      if (_currentPage > 0 && _currentPage < pages.length) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _pageController.jumpToPage(_currentPage);
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading book: $e')),
        );
      }
    }
  }

  Future<void> _updateProgress() async {
    final progress = _pages.isEmpty ? 0.0 : (_currentPage + 1) / _pages.length;
    await _bookService.updateBookProgress(widget.book.id, _currentPage, progress);
    widget.book.currentPage = _currentPage;
    widget.book.progress = progress;
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToPage(int page) {
    if (page >= 0 && page < _pages.length) {
      _pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _toggleBookmark() async {
    await _bookService.toggleBookmark(widget.book.id, _currentPage);
    setState(() {
      // Update local book state
      if (widget.book.bookmarks.contains(_currentPage)) {
        widget.book.bookmarks.remove(_currentPage);
      } else {
        widget.book.bookmarks.add(_currentPage);
        widget.book.bookmarks.sort();
      }
    });
    
    final isBookmarked = widget.book.bookmarks.contains(_currentPage);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isBookmarked ? 'Bookmark added' : 'Bookmark removed'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showBookmarks() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bookmarks',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (widget.book.bookmarks.isEmpty)
              const Text('No bookmarks yet')
            else
              ...widget.book.bookmarks.map((page) => ListTile(
                leading: const Icon(Icons.bookmark),
                title: Text('Page ${page + 1}'),
                subtitle: Text('${(((page + 1) / _pages.length) * 100).round()}%'),
                onTap: () {
                  Navigator.pop(context);
                  _goToPage(page);
                },
              )),
          ],
        ),
      ),
    );
  }

  void _showSettings() async {
    final result = await Navigator.of(context).push<ReadingSettings>(
      MaterialPageRoute(
        builder: (context) => SettingsScreen(settings: _settings),
      ),
    );
    
    if (result != null) {
      setState(() {
        _settings = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: _settings.backgroundColor,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_pages.isEmpty) {
      return Scaffold(
        backgroundColor: _settings.backgroundColor,
        appBar: AppBar(
          backgroundColor: _settings.surfaceColor,
          foregroundColor: _settings.textColor,
          title: Text(widget.book.title),
        ),
        body: const Center(
          child: Text('Unable to load book content'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _settings.backgroundColor,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          children: [
            // Main content
            PageView.builder(
              controller: _pageController,
              onPageChanged: (page) {
                setState(() {
                  _currentPage = page;
                });
                _updateProgress();
              },
              itemCount: _pages.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: _settings.padding,
                  child: SingleChildScrollView(
                    child: Text(
                      _pages[index],
                      style: _settings.getTextStyle(),
                      textAlign: TextAlign.justify,
                    ),
                  ),
                );
              },
            ),
            
            // Controls overlay
            if (_showControls) ...[
              // Top controls
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: _settings.surfaceColor.withOpacity(0.9),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top,
                    left: 16,
                    right: 16,
                    bottom: 16,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: _settings.textColor),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.book.title,
                              style: TextStyle(
                                color: _settings.textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${_currentPage + 1} of ${_pages.length}',
                              style: TextStyle(
                                color: _settings.textColor.withOpacity(0.7),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          widget.book.bookmarks.contains(_currentPage)
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: _settings.textColor,
                        ),
                        onPressed: _toggleBookmark,
                      ),
                      IconButton(
                        icon: Icon(Icons.bookmarks, color: _settings.textColor),
                        onPressed: _showBookmarks,
                      ),
                      IconButton(
                        icon: Icon(Icons.settings, color: _settings.textColor),
                        onPressed: _showSettings,
                      ),
                    ],
                  ),
                ),
              ),
              
              // Bottom controls
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: _settings.surfaceColor.withOpacity(0.9),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 16,
                    bottom: MediaQuery.of(context).padding.bottom + 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Progress bar
                      Row(
                        children: [
                          Text(
                            '${(((_currentPage + 1) / _pages.length) * 100).round()}%',
                            style: TextStyle(
                              color: _settings.textColor.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: _settings.textColor,
                                inactiveTrackColor: _settings.textColor.withOpacity(0.3),
                                thumbColor: _settings.textColor,
                                overlayColor: _settings.textColor.withOpacity(0.2),
                                trackHeight: 4,
                              ),
                              child: Slider(
                                value: (_currentPage + 1).toDouble(),
                                min: 1,
                                max: _pages.length.toDouble(),
                                divisions: _pages.length - 1,
                                onChanged: (value) {
                                  _goToPage(value.round() - 1);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // Navigation buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            icon: Icon(Icons.skip_previous, color: _settings.textColor),
                            onPressed: _currentPage > 0 ? _previousPage : null,
                          ),
                          IconButton(
                            icon: Icon(Icons.skip_next, color: _settings.textColor),
                            onPressed: _currentPage < _pages.length - 1 ? _nextPage : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
