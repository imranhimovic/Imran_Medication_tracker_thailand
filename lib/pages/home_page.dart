import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/user_bloc.dart'; // Import UserBloc file
import '../bloc/user_state.dart'; // Import UserState file
import '../bloc/user_event.dart';
import '../services/localization_service.dart'; // Import UserEvent file

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(localizations?.translate('home_title') ?? 'Home')),
      body: Column(
        children: [
          // Fetch Users Button
          ElevatedButton(
            onPressed: () {
              context.read<UserBloc>().add(LoadUsers()); // Trigger API Call
            },
            child: Text(localizations?.translate('fetch_users') ?? 'Fetch User'),
          ),

          // Display Users
          Expanded(
            child: BlocBuilder<UserBloc, UserState>(
              builder: (context, state) {
                if (state is UserLoading) {
                  return Center(child: CircularProgressIndicator());
                } else if (state is UserLoaded) {
                  return ListView.builder(
                    itemCount: state.users.length,
                    itemBuilder: (context, index) {
                      final user = state.users[index];
                      return ListTile(
                        title: Text(user.name),

                      );
                    },
                  );
                } else if (state is UserError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return Center(child: Text(localizations?.translate('fetch_users_prompt') ?? 'Press "Fetch Users" to load data.'));
              },
            ),
          ),

          // Existing Navigation Buttons
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/medication_log'),
            child: Text(localizations?.translate('medication_log') ?? 'Medication Log'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/reminders'),
            child: Text(localizations?.translate('set_reminders') ?? 'Set Reminders'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            child: Text(localizations?.translate('settings') ?? 'Settings'),
          ),
        ],
      ),
    );
  }
}
