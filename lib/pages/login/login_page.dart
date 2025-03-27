import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../home/home_page.dart';
import '/globals.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  bool isOtpSent = false;

  // Function to request OTP
  Future<void> requestOtp() async {
    print('Requesting OTP for phone: ${phoneController.text}'); // Debugging
    final response = await http.post(
      Uri.parse(
          'http://54.254.89.173:80/api/send_otp'), // Replace with your backend URL
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phoneController.text}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final otp = data['otp']; // Extract the OTP from the response
      print('OTP: $otp'); // Print the OTP to the console for testing

      setState(() {
        isOtpSent = true; // OTP sent successfully
        otpController.text =
            otp.toString(); // Automatically populate the OTP field
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('OTP sent successfully!')),
      );
    } else {
      print('Failed to send OTP: ${response.body}'); // Debugging
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send OTP: ${response.body}')),
      );
    }
  }

  // Function to verify OTP
  Future<void> verifyOtp() async {
    final response = await http.post(
      Uri.parse(
          'http://54.254.89.173:80/api/login'), // Replace with your backend URL
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'phone': phoneController.text,
        'otp': otpController.text,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['key'];
      final elderlyId = data['elderly_id'];
      final firstName = data['first_name'];
      final lastName = data['last_name'];

      // Save token securely
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setInt('elderly_id', elderlyId);
      await prefs.setString('first_name', firstName);
      await prefs.setString('last_name', lastName);

      //Store elderly_id in globalElderlyId;
      globalElderlyId = elderlyId;
      globalElderlyFirstName = firstName;
      globalElderlyLastName = lastName;

      // Navigate to Home Page
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(elderlyId: elderlyId),
          ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: ${response.body}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: phoneController,
              decoration: InputDecoration(labelText: 'Phone Number'),
              keyboardType: TextInputType.phone,
            ),
            if (isOtpSent) ...[
              SizedBox(height: 16),
              TextField(
                controller: otpController,
                decoration: InputDecoration(labelText: 'OTP'),
                keyboardType: TextInputType.number,
              ),
            ],
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: isOtpSent ? verifyOtp : requestOtp,
              child: Text(isOtpSent ? 'Verify OTP' : 'Request OTP'),
            ),
          ],
        ),
      ),
    );
  }
}
