import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TelephoneInput extends StatelessWidget {
  final TextEditingController controller;
  final String placeholder;
  final bool isInvalid;


  const TelephoneInput({
    Key? key,
    required this.controller,
    this.placeholder = 'Enter phone number',
    this.isInvalid = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.phone,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly, // Allow only digits
        LengthLimitingTextInputFormatter(10), // Limit to 10 digits
        _PhoneNumberFormatter(), // Custom formatter for XXX-XXX-XXXX
      ],
      decoration: InputDecoration(
        hintText: placeholder,
        prefixIcon: Icon(Icons.phone, color: Colors.blue[800]), // Telephone icon
        suffixIcon: Icon(Icons.phone_android, color: Colors.brown[700]), // Icon at the end
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: isInvalid ? Colors.red : Colors.grey, // Change color based on isInvalid
          ),
        ),
        errorText: isInvalid ? 'Phone number is not registered' : null,
      ),
    );
  }
}

class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;

    // Format the input as XXX-XXX-XXXX
    String formatted = '';
    if (text.length <= 3) {
      formatted = text;
    } else if (text.length <= 6) {
      formatted = '${text.substring(0, 3)}-${text.substring(3)}';
    } else {
      formatted =
      '${text.substring(0, 3)}-${text.substring(3, 6)}-${text.substring(6)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}