// widgets/profile_form.dart

import 'package:flutter/material.dart';

class ProfileForm extends StatelessWidget {
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final bool isEditing;
  final Function onEditingChanged;

  const ProfileForm({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.isEditing,
    required this.onEditingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField("First Name", firstNameController),
        _buildTextField("Last Name", lastNameController),
        _buildActionButton(onEditingChanged),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        enabled: isEditing,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: ElevatedButton(
        onPressed: () => onEditingChanged(),
        child: Text(isEditing ? 'Save' : 'Edit Profile'),
      ),
    );
  }

  Widget _buildActionButton(Function onEditingChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: ElevatedButton(
        onPressed: () => onEditingChanged(),
        child: Text(isEditing ? 'Save' : 'Edit Profile'),
      ),
    );
  }
}
