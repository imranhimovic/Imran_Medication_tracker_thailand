import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../widgets/buttons/send_otp_button.dart';
import '../register/phone_input_page.dart';
import '../../widgets/text input/telephone_input_form.dart'; // Import the custom widget
import 'otp_page.dart'; // Import the OTP page

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController phoneController = TextEditingController();
  bool isLoading = false;
  bool isPhoneInvalid = false;

  // Function to request OTP
  Future<void> requestOtp() async {
    setState(() {
      isLoading = true;
    });

    try {
      final sanitizedPhone = phoneController.text.replaceAll(RegExp(r'\D'), '');

      final response = await http.post(
        Uri.parse('http://54.254.89.173:80/api/send_otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': sanitizedPhone, 'type': 'login'}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final otp = data['otp']; // Simulated OTP
        print(otp);
        setState(() {
          isPhoneInvalid = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent successfully!')),
        );

        // Navigate to the OTP page and pass the OTP
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtpPage(phoneNumber: sanitizedPhone),
          ),
        );
      } else {
        final error = jsonDecode(response.body)['error'];

        setState(() {
          isPhoneInvalid = error == 'User not registered';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send OTP: $error')),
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
      appBar: AppBar(
        title: const Text(
          'Medication Tracker',
          style: TextStyle(
            color: Colors.white, // White color for AppBar text
          ),
        ),
        backgroundColor: Colors.brown,
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  SizedBox(height: 50),
                  Text(
                    'Login to your account',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.brown,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 30),
                  Text(
                    'Enter phone number',
                    style: TextStyle(fontSize: 16, color: Colors.black),
                    textAlign: TextAlign.left,
                  ),
                  SizedBox(height: 16),
                  TelephoneInput(
                    controller: phoneController,
                    placeholder: '08X-XXX-XXXX',
                    isInvalid: isPhoneInvalid, // ← if you’re using validation
                  ),
                  SizedBox(height: 32),
                  StyledButton(
                    text: 'Request OTP',
                    onPressed: requestOtp,
                    isLoading: isLoading,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => PhoneInputPage()),
                        );
                      },
                      child: Text.rich(
                        TextSpan(
                          text: "Don't have an account? ",
                          style: TextStyle(color: Colors.brown, fontSize: 16),
                          children: [
                            TextSpan(
                              text: 'Sign up',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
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
}
