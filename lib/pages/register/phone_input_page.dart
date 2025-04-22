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
        backgroundColor: const Color(0xFFFDF8F1),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [const SizedBox(height: 130),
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
                'Register your account',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown[700],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24,),
              const Text(
                'Enter your phone number',
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              const SizedBox(height: 16),
              TelephoneInput(
                controller: phoneController,
                placeholder: '08X-XXX-XXXX',
              ),
              const SizedBox(height: 16),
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
      ),
    );
  }
}