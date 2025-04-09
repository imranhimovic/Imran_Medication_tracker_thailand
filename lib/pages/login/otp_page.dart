import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../globals.dart';
import '../home/home_page.dart';

class OtpPage extends StatefulWidget {
  final String phoneNumber; // Phone number passed from LoginPage
  final String otp; // OTP passed from LoginPage

  const OtpPage({Key? key, required this.phoneNumber, required this.otp}) : super(key: key);

  @override
  _OtpPageState createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  bool isLoading = false;

  // Controllers for each OTP field
  final List<TextEditingController> otpControllers = List.generate(4, (_) => TextEditingController());

  @override
  void initState() {
    super.initState();
    // Pre-fill the OTP fields
    if (widget.otp.length == 4) {
      for (int i = 0; i < 4; i++) {
        otpControllers[i].text = widget.otp[i];
      }
    }
  }

  @override
  void dispose() {
    // Dispose all controllers
    for (var controller in otpControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // Function to verify OTP
  Future<void> verifyOtp() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Combine the OTP fields into a single string
      final otp = otpControllers.map((controller) => controller.text).join();

      final response = await http.post(
        Uri.parse('http://54.254.89.173:80/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': widget.phoneNumber,
          'otp': otp,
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
          SnackBar(content: Text('Failed to verify OTP: $error')),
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
        title: const Text('Verify OTP'),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 50),
            Text(
              'Enter the OTP sent to ${widget.phoneNumber}',
              style: const TextStyle(fontSize: 18, color: Colors.brown),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (index) {
                return SizedBox(
                  width: 50,
                  child: TextField(
                    controller: otpControllers[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    decoration: const InputDecoration(
                      counterText: '', // Hide the character counter
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty && index < 3) {
                        // Move to the next field automatically
                        FocusScope.of(context).nextFocus();
                      }
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 30),
            if (isLoading)
              const CircularProgressIndicator()
            else
              ElevatedButton(
                onPressed: verifyOtp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 32.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: const Text(
                  'Verify OTP',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                // Resend OTP logic
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('OTP resent successfully!')),
                );
              },
              child: const Text(
                'Resend OTP',
                style: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}