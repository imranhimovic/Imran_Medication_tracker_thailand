import 'package:flutter/material.dart';
import 'package:medicine_tracker/services/localization_service.dart';
import 'package:medicine_tracker/app_settings.dart';
import 'package:provider/provider.dart';

class FontSizeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);
    final localizations = AppLocalizations.of(context);

    return Expanded(
      child: Card(
        color: Colors.grey[350],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey[400]!, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text(
                localizations?.translate('font_size') ?? 'Font Size',
                style: TextStyle(fontSize: settings.textSize, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButton<double>(
                isExpanded: true,
                value: settings.textSize,
                items: [24, 28, 30].map((size) {
                  return DropdownMenuItem<double>(
                    value: size.toDouble(),
                    child: Text(size.toString(), style: TextStyle(fontSize: settings.textSize)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    settings.setTextSize(value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
