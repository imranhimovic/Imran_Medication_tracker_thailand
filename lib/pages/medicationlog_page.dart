import 'package:flutter/material.dart';
import 'package:medicine_tracker/services/localization_service.dart';

class MedicationLogPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(localizations?.translate('medication_log') ?? 'Medication Log')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(localizations?.translate('medication_tracking_page') ?? 'Medication Tracking Page'),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(localizations?.translate('back_to_home') ?? 'Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
