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
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => UserDetailsPage2(
          phoneNumber: phoneNumber,
          secret: secret,
          firstName: firstName,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0); // Slide from right
          const end = Offset.zero;
          const curve = Curves.ease;

          final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: Duration(milliseconds: 400), // adjust speed here
      ),
    );

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F1),


      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 150.0),
            Text(
              'Enter your first name',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.brown[700],
              ),
              textAlign: TextAlign.center,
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
      ),
    );
  }
}