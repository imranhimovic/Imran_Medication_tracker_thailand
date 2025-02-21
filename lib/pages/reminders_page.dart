import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import '../services/localization_service.dart';

class reminders_page extends StatefulWidget {
  @override
  _reminders_pageState createState() => _reminders_pageState();
}

class _reminders_pageState extends State<reminders_page> {
  String currentTime = "";
  Map<String, dynamic> medicineData = {};
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _updateTime(); // Start updating the time every second
    _fetchMedicineData(); // Fetch medication details
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }

  void _updateTime() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          currentTime = TimeOfDay.now().format(context); // Get formatted time
        });
      }
    });
  }

  void _fetchMedicineData() {
    // Simulating a JSON response from an API
    String jsonResponse =
        '{"medicine_name": "Paracetamol", "medicine_pic": "https://ajp.com.au/wp-content/uploads/2015/03/Dollarphotoclub_75783184.jpg", "medicine_amount": 2}';

    if (mounted) {
      setState(() {
        medicineData = jsonDecode(jsonResponse); // Convert JSON string to Map
      });
    }
  }

  void _confirmMedication() {
    // This function simulates recording medication intake (could update a database)
    print("Medication taken: ${medicineData['medicine_name']}");
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations?.translate('reminders') ?? 'Reminders')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Display the current time (large, like iPhone home screen)
          Text(
            currentTime,
            style: TextStyle(fontSize: 64, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20),

          // Centered container for medicine image
          Center(
            child:
                medicineData.isNotEmpty && medicineData['medicine_pic'] != null
                    ? Image.network(medicineData['medicine_pic'], height: 150)
                    : Image.asset('assets/default_medicine.png', height: 150),
          ),
          SizedBox(height: 20),

          // Medicine Name
          Center(
            child: Text(
              medicineData['medicine_name'] ?? "Unknown Medicine",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 10),

          // Medicine Amount
          Center(
            child: Text(
              localizations?.translate("take_label").replaceAll("{amount}", (medicineData['medicine_amount'] ?? 0).toString())
                  ?? "Take: ${medicineData['medicine_amount'] ?? 0} tablets",
              style: TextStyle(fontSize: 18),
            ),
          ),
          SizedBox(height: 30),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ElevatedButton(
          onPressed: _confirmMedication,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green, // Green button
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.zero, // Square shape
            ),
            minimumSize: Size(double.infinity, 60), // Full-width button
          ),
          child: Text(
            localizations?.translate('take_it_button') ?? 'Take It!',
            style: TextStyle(fontSize: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
