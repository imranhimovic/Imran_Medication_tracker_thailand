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
          'WELCOME TO YAAYAA',
          style: TextStyle(
            color: Colors.white, // White color for AppBar text
          ),
        ),
        backgroundColor: Colors.brown,
      ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 32),
              Center(
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[200],
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/icon/app_icon.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Login to your account',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown[700],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'Enter phone number',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    TelephoneInput(
                      controller: phoneController,
                      placeholder: '08X-XXX-XXXX',
                      isInvalid: isPhoneInvalid,
                    ),
                    const SizedBox(height: 32),
                    StyledButton(
                      text: 'Request OTP',
                      onPressed: requestOtp,
                      isLoading: isLoading,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => PhoneInputPage()),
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
            ],
          ),
        ),

    );
  }
}
