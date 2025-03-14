import 'package:flutter/material.dart';
import 'package:medicine_tracker/services/localization_service.dart';

class LoginPage extends StatelessWidget {
  @override

  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations?.translate('login') ?? 'Login')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/home');
          },
          child: Text('Login'),
        ),
      ),
    );
  }
}
