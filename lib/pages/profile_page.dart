import 'package:flutter/material.dart';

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
  TextEditingController phoneController = TextEditingController(text: "080-xxx-xxxx");
  TextEditingController birthdateController = TextEditingController(text: "30 Nov 2020");

  // Gender dropdown values
  final List<String> genderOptions = ["Female", "Male", "Others"];
  late String selectedGender;

  // Static data for the related person (caretaker or elderly)
  final String relatedPersonName = "John Doe"; // Replace with actual logic
  final String relatedPersonAge = "70";
  final String relatedPersonGender = "Male";
  final String relatedPersonPhone = "081-xxx-xxxx";

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    ageController = TextEditingController(text: widget.age);
    selectedGender = widget.gender;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[300],
                  child: const Icon(Icons.person, size: 50, color: Colors.white),
                ),
              ),
              const SizedBox(height: 20),
              _buildTextField("Name", nameController),
              _buildTextField("Age", ageController),
              _buildGenderDropdown(),
              _buildTextField("Phone No.", phoneController),
              _buildTextField("Birthdate", birthdateController),
              const SizedBox(height: 20),

              // Related Person Section (Caretaker or Elderly)
              _buildRelatedPersonCard(),
            ],
          ),
        ),
      ),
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
            style: const TextStyle(fontSize: 25, color: Colors.black), // Set font size
            items: genderOptions.map((String gender) {
              return DropdownMenuItem<String>(
                value: gender,
                child: Text(
                  gender,
                  style: const TextStyle(fontSize: 25), // Ensure the font size matches
                ),
              );
            }).toList(),
            onChanged: isEditing
                ? (String? newValue) {
              if (newValue != null) {
                setState(() {
                  selectedGender = newValue;
                });
              }
            }
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildRelatedPersonCard() {
    List<Map<String, String>> elderlyList = [
      {
        "name": "John Doe",
        "age": "70",
        "gender": "Male",
        "phone": "081-xxx-xxxx",
      },
      {
        "name": "Jane Smith",
        "age": "75",
        "gender": "Female",
        "phone": "082-xxx-xxxx",
      },
    ];

    return Card(
      color: Colors.grey[200],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isCaretaker ? "Elderly" : "Caretaker",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (widget.isCaretaker)
              Column(
                children: elderlyList.map((elderly) {
                  return _buildElderlyInfoCard(elderly);
                }).toList(),
              )
            else
              _buildCaretakerInfoCard(),
          ],
        ),
      ),
    );
  }

// Elderly Info Card (used when user is a caretaker)
  Widget _buildElderlyInfoCard(Map<String, String> elderly) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.grey[400],
              child: const Icon(Icons.person, size: 30, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Name: ${elderly["name"]}", style: const TextStyle(fontSize: 16)),
                Text("Age: ${elderly["age"]}", style: const TextStyle(fontSize: 16)),
                Text("Gender: ${elderly["gender"]}", style: const TextStyle(fontSize: 16)),
                Text("Phone No.: ${elderly["phone"]}", style: const TextStyle(fontSize: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }

// Caretaker Info Card (used when user is elderly)
  Widget _buildCaretakerInfoCard() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.grey[400],
              child: const Icon(Icons.person, size: 30, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Name: John Doe", style: const TextStyle(fontSize: 16)),
                Text("Age: 40", style: const TextStyle(fontSize: 16)),
                Text("Gender: Male", style: const TextStyle(fontSize: 16)),
                Text("Phone No.: 083-xxx-xxxx", style: const TextStyle(fontSize: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
