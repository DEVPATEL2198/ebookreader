import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart' as file_picker;
import 'package:path/path.dart' as path;
import '../models/book.dart';
import 'file_reader_service.dart';

class BookService {
  static const String _booksKey = 'books';
  static const String _currentBookKey = 'current_book_id';

  // Get all books from storage
  Future<List<Book>> getBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final booksJson = prefs.getStringList(_booksKey) ?? [];
    
    List<Book> books = [];
    for (String bookJsonString in booksJson) {
      try {
        final bookMap = jsonDecode(bookJsonString) as Map<String, dynamic>;
        books.add(Book.fromJson(bookMap));
      } catch (e) {
        // Skip invalid book entries
        continue;
      }
    }
    
    return books;
  }

  // Save books to storage
  Future<void> saveBooks(List<Book> books) async {
    final prefs = await SharedPreferences.getInstance();
    final booksJson = books.map((book) => jsonEncode(book.toJson())).toList();
    await prefs.setStringList(_booksKey, booksJson);
  }

  // Add a new book
  Future<Book?> addBook() async {
    try {
      final supportedExtensions = FileReaderService.getSupportedExtensions()
          .map((ext) => ext.substring(1)) // Remove the dot
          .toList();
      
      file_picker.FilePickerResult? result = await file_picker.FilePicker.platform.pickFiles(
        type: file_picker.FileType.custom,
        allowedExtensions: supportedExtensions,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        final fileName = path.basenameWithoutExtension(file.path);
        final fileType = FileReaderService.getFileType(file.path);

        // Check if file type is supported
        if (fileType == FileType.unsupported) {
          throw Exception('Unsupported file type. ${FileReaderService.getSupportedFormatsDescription()}');
        }

        // Try to read the content to validate the file and estimate pages
        String content;
        try {
          content = await FileReaderService.readFileContent(file.path);
        } catch (e) {
          throw Exception('Unable to read file content: $e');
        }

        // Create book object
        final book = Book(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: fileName,
          author: _extractAuthor(fileName, fileType), 
          filePath: file.path,
          addedDate: DateTime.now(),
          fileType: fileType,
        );

        // Calculate total pages based on content and file type
        book.totalPages = FileReaderService.estimatePages(content, fileType);

        // Add to existing books
        final books = await getBooks();
        books.add(book);
        await saveBooks(books);

        return book;
      }
    } catch (e) {
      rethrow;
    }
    
    return null;
  }

  // Delete a book
  Future<void> deleteBook(String bookId) async {
    final books = await getBooks();
    books.removeWhere((book) => book.id == bookId);
    await saveBooks(books);
  }

  // Update book progress
  Future<void> updateBookProgress(String bookId, int currentPage, double progress) async {
    final books = await getBooks();
    final bookIndex = books.indexWhere((book) => book.id == bookId);
    
    if (bookIndex != -1) {
      books[bookIndex].currentPage = currentPage;
      books[bookIndex].progress = progress;
      await saveBooks(books);
    }
  }

  // Add/remove bookmark
  Future<void> toggleBookmark(String bookId, int page) async {
    final books = await getBooks();
    final bookIndex = books.indexWhere((book) => book.id == bookId);
    
    if (bookIndex != -1) {
      final book = books[bookIndex];
      if (book.bookmarks.contains(page)) {
        book.bookmarks.remove(page);
      } else {
        book.bookmarks.add(page);
        book.bookmarks.sort();
      }
      await saveBooks(books);
    }
  }

  // Read book content using the appropriate file reader
  Future<String> readBookContent(String filePath) async {
    return await FileReaderService.readFileContent(filePath);
  }

  // Get current reading book
  Future<String?> getCurrentBookId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentBookKey);
  }

  // Set current reading book
  Future<void> setCurrentBookId(String bookId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentBookKey, bookId);
  }

  // Split content into pages based on file type
  List<String> splitIntoPages(String content, FileType fileType) {
    return FileReaderService.splitContentIntoPages(content, fileType);
  }

  // Extract author from filename (basic implementation)
  String _extractAuthor(String fileName, FileType fileType) {
    // Simple heuristic: look for common patterns like "Author - Title" or "Title by Author"
    if (fileName.contains(' - ')) {
      final parts = fileName.split(' - ');
      if (parts.length >= 2) {
        return parts[0].trim();
      }
    }
    
    if (fileName.toLowerCase().contains(' by ')) {
      final parts = fileName.toLowerCase().split(' by ');
      if (parts.length >= 2) {
        return parts[1].trim();
      }
    }
    
    // Default fallback based on file type
    switch (fileType) {
      case FileType.pdf:
        return 'PDF Document';
      case FileType.excel:
        return 'Spreadsheet';
      case FileType.text:
      default:
        return 'Unknown Author';
    }
  }
}
