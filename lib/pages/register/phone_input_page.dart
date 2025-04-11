import 'package:flutter/material.dart';
import '../../widgets/text input/telephone_input_form.dart';
import 'otp_verification_page.dart';
import '../../widgets/buttons/send_otp_button.dart'; // Import the StyledButton widget

class PhoneInputPage extends StatelessWidget {
  final TextEditingController phoneController = TextEditingController();
  bool isLoading = false;



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Register',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 50),
            const Text(
              'Enter your phone number',
              style: TextStyle(fontSize: 16, color: Colors.black),
            ),
            const SizedBox(height: 16),
            TelephoneInput(
              controller: phoneController,
              placeholder: '08X-XXX-XXXX',
            ),
            const SizedBox(height: 32),
            Center(
              child: StyledButton(
                text: 'Request OTP',
                onPressed: () {
                  final sanitizedPhone = phoneController.text.replaceAll(RegExp(r'\D'), '');

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          OtpVerificationPage(phoneNumber: sanitizedPhone),
                    ),
                  );
                },
                isLoading: isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}