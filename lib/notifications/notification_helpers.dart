String formatMedicationInfo(List<Map<String, String>> tasks) {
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

Map<String, dynamic> formatPayload(int scheduleId, String note,
    {int? systolic, int? diastolic, int? pulse, int? sugarLevel, String status="Performed"}) {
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
    return {'schedule_id': scheduleId, 'status': status, "note": note, 
      "sugar_level": sugarLevel};
  } else {
    if (status == "Performed") status = "Taken";
    return {'schedule_id': scheduleId, 'status': status, "note": note};
  }
}
