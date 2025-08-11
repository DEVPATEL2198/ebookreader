import 'package:flutter/material.dart';
import '../models/reading_settings.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  final ReadingSettings settings;

  const SettingsScreen({super.key, required this.settings});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settingsService = SettingsService();
  late ReadingSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.settings;
  }

  Future<void> _saveSettings() async {
    await _settingsService.saveSettings(_settings);
    if (mounted) {
      Navigator.of(context).pop(_settings);
    }
  }

  void _updateFontSize(double fontSize) {
    setState(() {
      _settings = _settings.copyWith(fontSize: fontSize);
    });
  }

  void _updateTheme(ReadingTheme theme) {
    setState(() {
      _settings = _settings.copyWith(theme: theme);
    });
  }

  void _updateLineHeight(double lineHeight) {
    setState(() {
      _settings = _settings.copyWith(lineHeight: lineHeight);
    });
  }

  String _getThemeName(ReadingTheme theme) {
    switch (theme) {
      case ReadingTheme.light:
        return 'Light';
      case ReadingTheme.dark:
        return 'Dark';
      case ReadingTheme.sepia:
        return 'Sepia';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _settings.backgroundColor,
      appBar: AppBar(
        backgroundColor: _settings.surfaceColor,
        foregroundColor: _settings.textColor,
        title: const Text('Reading Settings'),
        actions: [
          TextButton(
            onPressed: _saveSettings,
            child: Text(
              'Save',
              style: TextStyle(color: _settings.textColor),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Selection
          Card(
            color: _settings.surfaceColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme',
                    style: TextStyle(
                      color: _settings.textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: ReadingTheme.values.map((theme) {
                      final isSelected = _settings.theme == theme;
                      return GestureDetector(
                        onTap: () => _updateTheme(theme),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _settings.textColor.withOpacity(0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _settings.textColor.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: _getThemeBackgroundColor(theme),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey,
                                    width: 1,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    'Aa',
                                    style: TextStyle(
                                      color: _getThemeTextColor(theme),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _getThemeName(theme),
                                style: TextStyle(
                                  color: _settings.textColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Font Size
          Card(
            color: _settings.surfaceColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Font Size',
                    style: TextStyle(
                      color: _settings.textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        'A',
                        style: TextStyle(
                          color: _settings.textColor,
                          fontSize: 12,
                        ),
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: _settings.textColor,
                            inactiveTrackColor: _settings.textColor.withOpacity(0.3),
                            thumbColor: _settings.textColor,
                            overlayColor: _settings.textColor.withOpacity(0.2),
                          ),
                          child: Slider(
                            value: _settings.fontSize,
                            min: 12,
                            max: 24,
                            divisions: 12,
                            onChanged: _updateFontSize,
                          ),
                        ),
                      ),
                      Text(
                        'A',
                        style: TextStyle(
                          color: _settings.textColor,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                  Center(
                    child: Text(
                      '${_settings.fontSize.round()}pt',
                      style: TextStyle(
                        color: _settings.textColor.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Line Height
          Card(
            color: _settings.surfaceColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Line Spacing',
                    style: TextStyle(
                      color: _settings.textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _settings.textColor,
                      inactiveTrackColor: _settings.textColor.withOpacity(0.3),
                      thumbColor: _settings.textColor,
                      overlayColor: _settings.textColor.withOpacity(0.2),
                    ),
                    child: Slider(
                      value: _settings.lineHeight,
                      min: 1.0,
                      max: 2.0,
                      divisions: 10,
                      onChanged: _updateLineHeight,
                    ),
                  ),
                  Center(
                    child: Text(
                      '${_settings.lineHeight.toStringAsFixed(1)}x',
                      style: TextStyle(
                        color: _settings.textColor.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Preview
          Card(
            color: _settings.surfaceColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preview',
                    style: TextStyle(
                      color: _settings.textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _settings.backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _settings.textColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      'This is how your text will appear when reading. The quick brown fox jumps over the lazy dog. Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
                      style: _settings.getTextStyle(),
                      textAlign: TextAlign.justify,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getThemeBackgroundColor(ReadingTheme theme) {
    switch (theme) {
      case ReadingTheme.light:
        return Colors.white;
      case ReadingTheme.dark:
        return const Color(0xFF121212);
      case ReadingTheme.sepia:
        return const Color(0xFFF4F1EA);
    }
  }

  Color _getThemeTextColor(ReadingTheme theme) {
    switch (theme) {
      case ReadingTheme.light:
        return Colors.black87;
      case ReadingTheme.dark:
        return Colors.white;
      case ReadingTheme.sepia:
        return const Color(0xFF5C4B37);
    }
  }
}
