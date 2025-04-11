import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/globals.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../widgets/buttons/send_otp_button.dart';
import '../home/home_page.dart';

class OtpPage extends StatefulWidget {
  final String phoneNumber;

  const OtpPage({Key? key, required this.phoneNumber}) : super(key: key);

  @override
  _OtpPageState createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final List<TextEditingController> otpControllers =
  List.generate(4, (_) => TextEditingController());
  bool isLoading = false;
  bool isResending = false;

  @override
  void initState() {
    super.initState();
    requestOtp(); // Automatically request OTP when the page loads
  }

  @override
  void dispose() {
    for (var controller in otpControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // Function to request OTP
  Future<void> requestOtp() async {
    setState(() {
      isResending = true;
    });

    try {
      final response = await http.post(
        Uri.parse('http://54.254.89.173:80/api/send_otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': widget.phoneNumber}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final otp = data['otp'].toString(); // Ensure OTP is treated as a string

        // Pre-fill the OTP fields
        for (int i = 0; i < otp.length && i < otpControllers.length; i++) {
          otpControllers[i].text = otp[i];
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent successfully!')),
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
        isResending = false;
      });
    }
  }

  // Function to verify OTP
  Future<void> verifyOtp() async {
    setState(() {
      isLoading = true;
    });

    try {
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
        final token = data['key']; // Extract the token
        final elderlyId = data['elderly_id'];
        final firstName = data['first_name'];
        final lastName = data['last_name'];

        // Save the token and user details in SharedPreferences (if needed)
// Save the token and user details in SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setInt('elderly_id', elderlyId);
        await prefs.setString('first_name', firstName);
        await prefs.setString('last_name', lastName);

        globalElderlyId=elderlyId;
        globalElderlyFirstName=firstName;
        globalElderlyLastName=lastName;


        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login successful!')),
        );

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
          SnackBar(content: Text('OTP verification failed: $error')),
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
          'Verify OTP',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 50),
            Text(
              'An OTP has been sent to ${widget.phoneNumber}',
              style: const TextStyle(fontSize: 16),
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
                      counterText: '',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty && index < 3) {
                        FocusScope.of(context).nextFocus();
                      }
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 30),

            StyledButton(
              text: 'Verify OTP',
              onPressed: verifyOtp,
              isLoading: isLoading,
            ),

            const SizedBox(height: 16),
            TextButton(
              onPressed: isResending ? null : requestOtp,
              child: isResending
                  ? const CircularProgressIndicator()
                  : const Text(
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