import 'package:flutter/material.dart';
import '../../widgets/buttons/send_otp_button.dart';
import 'user_details_page2.dart';

class UserDetailsPage1 extends StatelessWidget {
  final String phoneNumber;
  final int secret;

  UserDetailsPage1({Key? key, required this.phoneNumber, required this.secret})
      : super(key: key);

  final TextEditingController firstNameController = TextEditingController();

  // Function for the "Continue" button logic
  void handleContinue(BuildContext context) {
    final firstName = firstNameController.text.trim();
    if (firstName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your First Name')),
      );
      return;
    }

    // Navigate to the second page with the first name
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserDetailsPage2(
          phoneNumber: phoneNumber,
          secret: secret,
          firstName: firstName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'User Details - Step 1',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 150.0),
            const Text(
              'Enter your First Name',
              style: TextStyle(fontSize: 16, color: Colors.black),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: firstNameController,
              decoration: const InputDecoration(
                labelText: 'First Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),
            Center(
              child: StyledButton(
                text: 'Continue',
                onPressed: () => handleContinue(context), // Call the function here
                isLoading: false, // Set to true if you want to show a loading spinner
              ),
            ),
          ],
        ),
      ),
    );
  }
}