import '../services/file_reader_service.dart';

class Book {
  final String id;
  final String title;
  final String author;
  final String filePath;
  final DateTime addedDate;
  final FileType fileType;
  int currentPage;
  int totalPages;
  double progress;
  List<int> bookmarks;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.filePath,
    required this.addedDate,
    required this.fileType,
    this.currentPage = 0,
    this.totalPages = 0,
    this.progress = 0.0,
    List<int>? bookmarks,
  }) : bookmarks = bookmarks ?? [];

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'filePath': filePath,
      'addedDate': addedDate.toIso8601String(),
      'fileType': fileType.name,
      'currentPage': currentPage,
      'totalPages': totalPages,
      'progress': progress,
      'bookmarks': bookmarks,
    };
  }

  // Create from JSON
  factory Book.fromJson(Map<String, dynamic> json) {
    // Determine file type from saved value or infer from file path
    FileType fileType;
    if (json['fileType'] != null) {
      fileType = FileType.values.firstWhere(
        (e) => e.name == json['fileType'],
        orElse: () => FileReaderService.getFileType(json['filePath']),
      );
    } else {
      fileType = FileReaderService.getFileType(json['filePath']);
    }
    
    return Book(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      filePath: json['filePath'],
      addedDate: DateTime.parse(json['addedDate']),
      fileType: fileType,
      currentPage: json['currentPage'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      progress: (json['progress'] ?? 0.0).toDouble(),
      bookmarks: List<int>.from(json['bookmarks'] ?? []),
    );
  }

  // Copy with modifications
  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? filePath,
    DateTime? addedDate,
    FileType? fileType,
    int? currentPage,
    int? totalPages,
    double? progress,
    List<int>? bookmarks,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      filePath: filePath ?? this.filePath,
      addedDate: addedDate ?? this.addedDate,
      fileType: fileType ?? this.fileType,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      progress: progress ?? this.progress,
      bookmarks: bookmarks ?? this.bookmarks,
    );
  }
}
