import 'package:flutter/material.dart';
import '../widgets/profile_form.dart'; // Import the widget that handles the profile form.
import '../widgets/related_person_card.dart'; // Import the widget for related person card.

class ProfilePage extends StatefulWidget {
  final bool isCaretaker;
  String name;
  String age;
  String gender;

  ProfilePage({
    super.key,
    required this.isCaretaker,
    required this.name,
    required this.age,
    required this.gender,
  });

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isEditing = false;
  late TextEditingController nameController;
  late TextEditingController ageController;
  late String selectedGender;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    ageController = TextEditingController(text: widget.age);
    selectedGender = widget.gender;
  }

  @override
  Widget build(BuildContext context) {
    // Define different lists based on the user role (Elderly or Caretaker)
    List<Map<String, String>> relatedPersons = widget.isCaretaker
        ? [
      {"name": "John Doe", "age": "75", "gender": "Male"},
      {"name": "Jane Smith", "age": "80", "gender": "Female"},
    ]
        : [
      {"name": "Robert Johnson", "age": "60", "gender": "Male"},
      {"name": "Emily Davis", "age": "55", "gender": "Female"},
    ];

    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileAvatar(),
              const SizedBox(height: 20),
              ProfileForm(
                nameController: nameController,
                ageController: ageController,
                isEditing: isEditing,
                genderOptions: ["Female", "Male", "Others"],
                selectedGender: selectedGender,
                onGenderChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      selectedGender = newValue;
                    });
                  }
                },
                onEditingChanged: () {
                  setState(() {
                    isEditing = !isEditing;
                  });
                },
              ),
              SizedBox(
                width: double.infinity, // Ensures the card does not exceed screen width
                child: RelatedPersonCard(
                  isCaretaker: widget.isCaretaker, // Pass correct role flag
                  relatedPersons: relatedPersons, // Pass correct list based on the role
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Create a separate method to handle the profile avatar
  Widget _buildProfileAvatar() {
    return Center(
      child: CircleAvatar(
        radius: 50,
        backgroundColor: Colors.grey[300],
        child: const Icon(Icons.person, size: 50, color: Colors.white),
      ),
    );
  }

  // Create a separate method for the app bar
  AppBar _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () {
          Navigator.pop(context, {
            "name": nameController.text,
            "age": ageController.text,
            "gender": selectedGender,
          });
        },
      ),
      title: const Text("Profile"),
      actions: [
        IconButton(
          icon: Icon(isEditing ? Icons.check : Icons.edit),
          onPressed: () {
            setState(() {
              isEditing = !isEditing;
            });
          },
        ),
      ],
    );
  }
}
