import '../models/app_models.dart';

/// Builds today's available 30-minute delivery time slots.
///
/// Business rules:
/// 1. Minimum 1 full hour of lead time from [currentTime] (defaults to now).
/// 2. Start time rounds up to the next 30-minute boundary (:00 or :30).
///    - 9:00 AM -> 10:00 AM - 10:30 AM
///    - 9:10 AM -> 10:30 AM - 11:00 AM
/// 3. Strictly 30-minute intervals, today only, up to 11:30 PM - 12:00 AM.
/// 4. Returns an empty list after 10:30 PM (cutoff for same-day delivery).
List<DeliveryTimeSlot> buildTimeSlots([DateTime? currentTime]) {
  final now = currentTime ?? DateTime.now();

  // Add 1 full hour of prep & rider dispatch lead time.
  final afterLeadTime = now.add(const Duration(hours: 1));

  // Round up to the next 30-minute mark (:00 or :30).
  int startHour = afterLeadTime.hour;
  int startMinute = afterLeadTime.minute;
  int dayOffset = afterLeadTime.day != now.day ? 1 : 0;

  if (startMinute == 0) {
    startMinute = 0;
  } else if (startMinute <= 30) {
    startMinute = 30;
  } else {
    startMinute = 0;
    startHour += 1;
    if (startHour >= 24) {
      startHour = 0;
      dayOffset += 1;
    }
  }

  // No slots left today once we cross into tomorrow (past 10:30 PM).
  if (dayOffset > 0) return const [];

  final slots = <DeliveryTimeSlot>[];
  var slotStart = DateTime(now.year, now.month, now.day, startHour, startMinute);
  final endOfToday = DateTime(now.year, now.month, now.day, 24, 0);

  while (!slotStart.add(const Duration(minutes: 30)).isAfter(endOfToday)) {
    final slotEnd = slotStart.add(const Duration(minutes: 30));
    slots.add(
      DeliveryTimeSlot(
        id: '${slotStart.hour}:${slotStart.minute}',
        start: slotStart,
        end: slotEnd,
        label: '${formatClockTime(slotStart)} - ${formatClockTime(slotEnd)}',
        isEarliest: slots.isEmpty,
      ),
    );
    slotStart = slotEnd;
  }

  return slots;
}

/// Formats a DateTime into readable 12-hour time (e.g. "10:30 AM", "12:00 AM").
String formatClockTime(DateTime time) {
  final hour24 = time.hour;
  final period = hour24 >= 12 ? 'PM' : 'AM';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final minuteText = time.minute.toString().padLeft(2, '0');
  return '$hour12:$minuteText $period';
}
