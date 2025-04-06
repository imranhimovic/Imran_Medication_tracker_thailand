import 'package:intl/intl.dart';
import 'notification_store.dart';
import 'notification_service.dart';

class ScheduleManager {
  static Future<void> scheduleMedication({
    required String scheduleId,
    required DateTime time,
    required String medName,
  }) async {
    final scheduledIds = await NotificationStore.getScheduledIds();

    // already scheduled? skip
    if (scheduledIds.contains(scheduleId)) {
      print('Already scheduled for $scheduleId at ${DateFormat.Hm().format(time)}');
      return;
    }
    

    final timeKey = DateFormat.Hm().format(time); // "HH:mm"
    final timeToMeds = await NotificationStore.getTimeToMeds();

    print("meds at this time: $timeKey => ${timeToMeds[timeKey]}");

    final List<String> medsAtThisTime = timeToMeds[timeKey] ?? List<String>.from(<String>[]);
    medsAtThisTime.add(medName);
    timeToMeds[timeKey] = medsAtThisTime;

    // // Always use same id per timeKey to avoid duplicate notifications
    // final notificationId = timeKey.hashCode;

    await NotificationService.showScheduledNotification(
      id: int.parse(scheduleId),
      title: 'Medication Reminder',
      body: 'Take: ${medsAtThisTime.join(', ')}',
      dateTime: time,
      snoozeCount: 1
    );

    await NotificationStore.addScheduledId(scheduleId);
    await NotificationStore.saveTimeToMeds(timeToMeds);
    print("======================================");
    print("Scheduled notification for $scheduleId at ${DateFormat.Hm().format(time)}");
  }

  static int getWeekdayNumber(String weekday) {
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
}
