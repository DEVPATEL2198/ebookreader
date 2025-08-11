import 'package:flutter/material.dart';

enum ReadingTheme { light, dark, sepia }

class ReadingSettings {
  final double fontSize;
  final ReadingTheme theme;
  final double lineHeight;
  final EdgeInsets padding;
  final String fontFamily;

  const ReadingSettings({
    this.fontSize = 16.0,
    this.theme = ReadingTheme.light,
    this.lineHeight = 1.5,
    this.padding = const EdgeInsets.all(16.0),
    this.fontFamily = 'Default',
  });

  // Theme colors
  Color get backgroundColor {
    switch (theme) {
      case ReadingTheme.light:
        return Colors.white;
      case ReadingTheme.dark:
        return const Color(0xFF121212);
      case ReadingTheme.sepia:
        return const Color(0xFFF4F1EA);
    }
  }

  Color get textColor {
    switch (theme) {
      case ReadingTheme.light:
        return Colors.black87;
      case ReadingTheme.dark:
        return Colors.white;
      case ReadingTheme.sepia:
        return const Color(0xFF5C4B37);
    }
  }

  Color get surfaceColor {
    switch (theme) {
      case ReadingTheme.light:
        return Colors.grey[100]!;
      case ReadingTheme.dark:
        return const Color(0xFF1E1E1E);
      case ReadingTheme.sepia:
        return const Color(0xFFEDE8DC);
    }
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'fontSize': fontSize,
      'theme': theme.name,
      'lineHeight': lineHeight,
      'paddingLeft': padding.left,
      'paddingTop': padding.top,
      'paddingRight': padding.right,
      'paddingBottom': padding.bottom,
      'fontFamily': fontFamily,
    };
  }

  // Create from JSON
  factory ReadingSettings.fromJson(Map<String, dynamic> json) {
    return ReadingSettings(
      fontSize: (json['fontSize'] ?? 16.0).toDouble(),
      theme: ReadingTheme.values.firstWhere(
        (e) => e.name == (json['theme'] ?? 'light'),
        orElse: () => ReadingTheme.light,
      ),
      lineHeight: (json['lineHeight'] ?? 1.5).toDouble(),
      padding: EdgeInsets.only(
        left: (json['paddingLeft'] ?? 16.0).toDouble(),
        top: (json['paddingTop'] ?? 16.0).toDouble(),
        right: (json['paddingRight'] ?? 16.0).toDouble(),
        bottom: (json['paddingBottom'] ?? 16.0).toDouble(),
      ),
      fontFamily: json['fontFamily'] ?? 'Default',
    );
  }

  // Copy with modifications
  ReadingSettings copyWith({
    double? fontSize,
    ReadingTheme? theme,
    double? lineHeight,
    EdgeInsets? padding,
    String? fontFamily,
  }) {
    return ReadingSettings(
      fontSize: fontSize ?? this.fontSize,
      theme: theme ?? this.theme,
      lineHeight: lineHeight ?? this.lineHeight,
      padding: padding ?? this.padding,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }

  // Get text style
  TextStyle getTextStyle() {
    return TextStyle(
      fontSize: fontSize,
      height: lineHeight,
      color: textColor,
      fontFamily: fontFamily == 'Default' ? null : fontFamily,
    );
  }
}
