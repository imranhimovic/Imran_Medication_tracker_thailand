import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../widgets/buttons/send_otp_button.dart';
import '../login/login_page.dart';

class UserDetailsPage2 extends StatefulWidget {
  final String phoneNumber;
  final int secret;
  final String firstName;

  const UserDetailsPage2({
    Key? key,
    required this.phoneNumber,
    required this.secret,
    required this.firstName,
  }) : super(key: key);

  @override
  _UserDetailsPage2State createState() => _UserDetailsPage2State();
}

class _UserDetailsPage2State extends State<UserDetailsPage2> {
  final TextEditingController lastNameController = TextEditingController();
  bool isLoading = false;

  // Function to register the user
  Future<void> registerUser() async {
    final lastName = lastNameController.text.trim();

    if (lastName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your Last Name')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('http://54.254.89.173:80/api/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': widget.phoneNumber,
          'secret': widget.secret,
          'first_name': widget.firstName,
          'last_name': lastName,
        }),
      );

      if (response.statusCode == 200) {
        // Show success modal
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            Future.delayed(const Duration(seconds: 2), () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                    (route) => false,
              );
            });
            return AlertDialog(
              title: const Text('Success'),
              content: const Text('Account created successfully!'),
              actions: [
                Center(
                  child: CircularProgressIndicator(),
                ),
              ],
            );
          },
        );
      } else {
        final error = jsonDecode(response.body)['error'];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: $error')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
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
                'Enter your last name',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown[700],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: lastNameController,
                decoration: const InputDecoration(
                  labelText: 'Last Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: StyledButton(
                  text: 'Continue',
                  onPressed: registerUser, // Call the function here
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