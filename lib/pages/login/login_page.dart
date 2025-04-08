import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/globals.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../home/home_page.dart';
import '../register/phone_input_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  bool isOtpSent = false;
  bool isLoading = false;

  // Function to request OTP
  Future<void> requestOtp() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('http://54.254.89.173:80/api/send_otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phoneController.text}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final otp = data['otp']; // Simulated OTP

        setState(() {
          isOtpSent = true;
          otpController.text = otp.toString(); // Auto-fill OTP for testing
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OTP sent successfully!')),
        );
      } else {
        final error = jsonDecode(response.body)['error'];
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

  // Function to verify OTP
  Future<void> verifyOtp() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('http://54.254.89.173:80/api/login'),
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

        print(elderlyId);
        print(firstName);
        print(lastName);

        globalElderlyId=elderlyId;
        globalElderlyFirstName=firstName;
        globalElderlyLastName=lastName;

        // Save user details in SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setInt('elderly_id', elderlyId);
        await prefs.setString('first_name', firstName);
        await prefs.setString('last_name', lastName);

        // Navigate to Home Page
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(elderlyId: elderlyId),
          ),
        );
      } else {
        final error = jsonDecode(response.body)['error'];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: $error')),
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
              const SizedBox(height: 16),
              TextField(
                controller: otpController,
                decoration: InputDecoration(labelText: 'OTP'),
                keyboardType: TextInputType.number,
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: isLoading ? null : (isOtpSent ? verifyOtp : requestOtp),
              child: isLoading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text(isOtpSent ? 'Verify OTP' : 'Request OTP'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PhoneInputPage()),
                );
              },
              child: Text("Don't have an account? Sign up"),
            ),
          ],
        ),
      ),
    );
  }
}