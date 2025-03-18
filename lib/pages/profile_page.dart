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
  late TextEditingController genderController;
  TextEditingController phoneController = TextEditingController(text: "080-xxx-xxxx");
  TextEditingController birthdateController = TextEditingController(text: "30 Nov 2020");

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    ageController = TextEditingController(text: widget.age);
    genderController = TextEditingController(text: widget.gender);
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
              "gender": genderController.text,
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
              _buildTextField("Gender", genderController),
              _buildTextField("Phone No.", phoneController),
              _buildTextField("Birthdate", birthdateController),
              const SizedBox(height: 20),
              Text(
                widget.isCaretaker ? "Elderly" : "Caretakers",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildInfoCard(),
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
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: Colors.grey[300], // Grey background with no elevation (minimal look)
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(child: Icon(Icons.person)),
        title: Text(nameController.text),
        subtitle: Text("Age: ${ageController.text}  |  Gender: ${genderController.text}"),
      ),
    );
  }
}
