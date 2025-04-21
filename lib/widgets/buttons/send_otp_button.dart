import 'package:flutter/material.dart';

class StyledButton extends StatelessWidget {
  final String text; // Button text
  final VoidCallback onPressed; // Callback for button press
  final bool isLoading; // Show loading indicator if true

  const StyledButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF4B3425), // Brown button color
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 32.0),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.0), // Rounded corners
          ),
          elevation: 5, // Add slight shadow for better appearance
        ),
        child: isLoading
            ? const CircularProgressIndicator(
            color: Colors.white) // Loading spinner
            : Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white, // White text color
          ),
        ),
      ),
    );
  }
}