// widgets/profile_form.dart

import 'package:flutter/material.dart';

class ProfileForm extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController ageController;
  final bool isEditing;
  final List<String> genderOptions;
  final String selectedGender;
  final Function(String?) onGenderChanged;
  final Function onEditingChanged;

  const ProfileForm({
    super.key,
    required this.nameController,
    required this.ageController,
    required this.isEditing,
    required this.genderOptions,
    required this.selectedGender,
    required this.onGenderChanged,
    required this.onEditingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField("Name", nameController),
        _buildTextField("Age", ageController),
        _buildGenderDropdown(),
        _buildTextField("Phone No.", TextEditingController(text: "080-xxx-xxxx")),
        _buildTextField("Birthdate", TextEditingController(text: "30 Nov 2020")),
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
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: "Gender",
          border: OutlineInputBorder(),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedGender,
            isExpanded: true,
            style: const TextStyle(fontSize: 25, color: Colors.black),
            items: genderOptions.map((String gender) {
              return DropdownMenuItem<String>(
                value: gender,
                child: Text(gender, style: const TextStyle(fontSize: 25)),
              );
            }).toList(),
            onChanged: isEditing ? onGenderChanged : null,
          ),
        ),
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
