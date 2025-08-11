import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as path;
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:excel/excel.dart';

enum FileType { text, pdf, excel, unsupported }

class FileReaderService {
  static FileType getFileType(String filePath) {
    final extension = path.extension(filePath).toLowerCase();
    switch (extension) {
      case '.txt':
        return FileType.text;
      case '.pdf':
        return FileType.pdf;
      case '.xlsx':
      case '.xls':
        return FileType.excel;
      default:
        return FileType.unsupported;
    }
  }

  static String getFileTypeDisplayName(FileType fileType) {
    switch (fileType) {
      case FileType.text:
        return 'Text';
      case FileType.pdf:
        return 'PDF';
      case FileType.excel:
        return 'Excel';
      case FileType.unsupported:
        return 'Unsupported';
    }
  }

  static Future<String> readFileContent(String filePath) async {
    final fileType = getFileType(filePath);
    
    switch (fileType) {
      case FileType.text:
        return await _readTextFile(filePath);
      case FileType.pdf:
        return await _readPdfFile(filePath);
      case FileType.excel:
        return await _readExcelFile(filePath);
      case FileType.unsupported:
        throw Exception('Unsupported file type: ${path.extension(filePath)}');
    }
  }

  static Future<String> _readTextFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File not found: $filePath');
      }
      return await file.readAsString();
    } catch (e) {
      throw Exception('Error reading text file: $e');
    }
  }

  static Future<String> _readPdfFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File not found: $filePath');
      }

      final Uint8List bytes = await file.readAsBytes();
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      
      String extractedText = '';
      
      for (int i = 0; i < document.pages.count; i++) {
        final PdfTextExtractor textExtractor = PdfTextExtractor(document);
        final String pageText = textExtractor.extractText(startPageIndex: i, endPageIndex: i);
        
        if (pageText.isNotEmpty) {
          extractedText += 'Page ${i + 1}\n';
          extractedText += pageText;
          extractedText += '\n\n';
        }
      }
      
      document.dispose();
      
      if (extractedText.isEmpty) {
        throw Exception('No text content found in PDF file');
      }
      
      return extractedText.trim();
    } catch (e) {
      throw Exception('Error reading PDF file: $e');
    }
  }

  static Future<String> _readExcelFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File not found: $filePath');
      }

      final bytes = await file.readAsBytes();
      final excel = Excel.decodeBytes(bytes);
      
      String extractedText = '';
      
      for (String tableName in excel.tables.keys) {
        final table = excel.tables[tableName];
        if (table == null) continue;
        
        extractedText += 'Sheet: $tableName\n';
        extractedText += '=' * 40 + '\n\n';
        
        for (int rowIndex = 0; rowIndex < table.maxRows; rowIndex++) {
          final row = table.rows[rowIndex];
          List<String> cellValues = [];
          
          for (int colIndex = 0; colIndex < table.maxColumns; colIndex++) {
            final cell = rowIndex < row.length ? row[colIndex] : null;
            String cellValue = '';
            
            if (cell != null && cell.value != null) {
              cellValue = cell.value.toString().trim();
            }
            
            if (cellValue.isNotEmpty) {
              cellValues.add(cellValue);
            }
          }
          
          if (cellValues.isNotEmpty) {
            extractedText += cellValues.join(' | ') + '\n';
          }
        }
        
        extractedText += '\n\n';
      }
      
      if (extractedText.isEmpty) {
        throw Exception('No content found in Excel file');
      }
      
      return extractedText.trim();
    } catch (e) {
      throw Exception('Error reading Excel file: $e');
    }
  }

  static int estimatePages(String content, FileType fileType) {
    // Different estimation based on file type
    switch (fileType) {
      case FileType.text:
        return (content.length / 2000).ceil(); // ~2000 characters per page
      case FileType.pdf:
        // PDF content already includes page breaks, so estimate based on content length
        return (content.length / 3000).ceil(); // ~3000 characters per page for PDF
      case FileType.excel:
        // Excel content is usually more dense, so fewer characters per page
        return (content.length / 1500).ceil(); // ~1500 characters per page for Excel
      case FileType.unsupported:
        return 1;
    }
  }

  static List<String> splitContentIntoPages(String content, FileType fileType) {
    int wordsPerPage;
    
    switch (fileType) {
      case FileType.text:
        wordsPerPage = 300; // ~300 words per page for text files
        break;
      case FileType.pdf:
        wordsPerPage = 400; // ~400 words per page for PDF (already formatted)
        break;
      case FileType.excel:
        wordsPerPage = 200; // ~200 words per page for Excel (tabular data)
        break;
      case FileType.unsupported:
        wordsPerPage = 300;
        break;
    }
    
    // For PDF content that already has page markers, try to split by page
    if (fileType == FileType.pdf && content.contains('Page ')) {
      final pages = <String>[];
      final pageMarkers = content.split(RegExp(r'Page \d+\n'));
      
      for (int i = 1; i < pageMarkers.length; i++) {
        final pageContent = pageMarkers[i].trim();
        if (pageContent.isNotEmpty) {
          pages.add(pageContent);
        }
      }
      
      if (pages.isNotEmpty) {
        return pages;
      }
    }
    
    // Default word-based splitting
    final words = content.split(RegExp(r'\s+'));
    final pages = <String>[];
    
    for (int i = 0; i < words.length; i += wordsPerPage) {
      final endIndex = (i + wordsPerPage < words.length) 
          ? i + wordsPerPage 
          : words.length;
      final pageWords = words.sublist(i, endIndex);
      pages.add(pageWords.join(' '));
    }
    
    return pages.isEmpty ? [''] : pages;
  }

  static List<String> getSupportedExtensions() {
    return ['.txt', '.pdf', '.xlsx', '.xls'];
  }

  static String getSupportedFormatsDescription() {
    return 'Supported formats: Text (.txt), PDF (.pdf), Excel (.xlsx, .xls)';
  }
}
