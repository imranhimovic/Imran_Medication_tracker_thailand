import 'package:flutter/material.dart';
import 'package:medicine_tracker/services/localization_service.dart';
import 'package:medicine_tracker/app_settings.dart';
import 'package:provider/provider.dart';

class FontSizeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);
    final localizations = AppLocalizations.of(context);

    // Font size options
    final Map<String, double> fontSizeOptions = {
      'Small': 24.0,
      'Medium': 28.0,
      'Large': 30.0,
    };

    return Card(
      color: Colors.grey[350],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[400]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Left side (Font Size Label)
            Expanded(
              flex: 1,
              child: Center(
                child: Text(
                  localizations?.translate('font_size') ?? 'Font Size',
                  style: TextStyle(
                    fontSize: settings.textSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            // Right side (Selectable Font Sizes)
            Expanded(
              flex: 1,
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: fontSizeOptions.entries.map((entry) {
                    final String label = entry.key;
                    final double size = entry.value;
                    final bool isSelected = settings.textSize == size;

                    return GestureDetector(
                      onTap: () => settings.setTextSize(size),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: size,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            decoration: isSelected ? TextDecoration.underline : TextDecoration.none,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
