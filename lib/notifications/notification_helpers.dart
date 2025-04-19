import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

String formatMedicationInfo(List<Map<String, String>> tasks) {
  print(tasks);
  List<String> medications = [];
  List<String> activities = [];

  // Iterate through the meds list to classify items as medications or activities
  for (var item in tasks) {
    String medName = item['medName'] ?? '';
    if (medName == 'Blood Pressure' || medName == 'Blood Sugar Level') {
      activities.add(medName);
    } else {
      medications.add(medName);
    }
  }

  // Build the result string
  String result = '';

  if (medications.isNotEmpty) {
    result += 'Take: ${medications.join(', ')}';
  }

  if (activities.isNotEmpty) {
    if (result.isNotEmpty) {
      result +=
          '\n'; // Add newline if there are both medications and activities
    }
    result += 'Measure: ${activities.join(', ')}';
  }
  print("formatted medication info: $result");
  return result;
}

int getWeekdayNumber(String weekday) {
  switch (weekday.toLowerCase()) {
    case 'monday':
      return DateTime.monday;
    case 'tuesday':
      return DateTime.tuesday;
    case 'wednesday':
      return DateTime.wednesday;
    case 'thursday':
      return DateTime.thursday;
    case 'friday':
      return DateTime.friday;
    case 'saturday':
      return DateTime.saturday;
    case 'sunday':
      return DateTime.sunday;
    default:
      throw Exception('Invalid weekday: $weekday');
  }
}

Map<String, dynamic> formatPayload(int scheduleId,
    {String note = '',
    int? systolic,
    int? diastolic,
    int? pulse,
    int? sugarLevel,
    String status = "Performed"}) {
  if (status == "Missed") {
    return {
      'schedule_id': scheduleId,
      'status': "Missed",
      "note": note,
      "systolic": null,
      "diastolic": null,
      "pulse": null,
      "sugar_level": null
    };
  }

  if (systolic != null && diastolic != null && pulse != null) {
    return {
      'schedule_id': scheduleId,
      'status': status,
      "note": note,
      "systolic": systolic,
      "diastolic": diastolic,
      "pulse": pulse
    };
  } else if (sugarLevel != null) {
    return {
      'schedule_id': scheduleId,
      'status': status,
      "note": note,
      "sugar_level": sugarLevel
    };
  } else {
    if (status == "Performed") status = "Taken";
    return {'schedule_id': scheduleId, 'status': status, "note": note};
  }
}

Future<Map<String, dynamic>> buildPayloadFromScheduleIds(List<int> ids) async {
  final prefs = await SharedPreferences.getInstance();

  List<Map<String, String>> medications = [];
  List<Map<String, String>> measurements = [];

  for (int id in ids) {
    final rawMeta = prefs.getString('schedule_meta_$id');
    if (rawMeta == null) continue;

    final meta = jsonDecode(rawMeta);

    final medName = meta['med_name'] ?? '';
    final dosage = meta['dosage']; // will be null for activities

    if (medName == 'Blood Pressure') {
      measurements.add({'type': 'blood_pressure'});
    } else if (medName == 'Blood Sugar Level') {
      measurements.add({'type': 'blood_sugar'});
    } else {
      medications.add({
        'name': medName,
        'dosage': dosage ?? 'N/A',
      });
    }
  }

  return {
    'medications': medications,
    'measurements': measurements,
  };
}

String getIconFromBody(String body) {
  if (body.contains('Blood Pressure')) {
    return 'bp';
  } else if (body.contains('Blood Sugar Level')) {
    return 'bs';
  } else {
    return 'medicine';
  }
}
