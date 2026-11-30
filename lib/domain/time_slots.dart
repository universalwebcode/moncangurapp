/// Clock labels from [startMinutes] through [endMinutes], every [stepMinutes].
List<String> clockSlots({int startMinutes = 0, int endMinutes = 23 * 60 + 45, int stepMinutes = 15}) {
  final slots = <String>[];
  for (var minute = startMinutes; minute <= endMinutes; minute += stepMinutes) {
    final hour = minute ~/ 60;
    final rest = minute % 60;
    slots.add('${hour.toString().padLeft(2, '0')}:${rest.toString().padLeft(2, '0')}');
  }
  return slots;
}

/// Kept for callers that still want a 30-minute grid.
List<String> halfHourSlots({int startMinutes = 0, int endMinutes = 23 * 60 + 30}) {
  return clockSlots(startMinutes: startMinutes, endMinutes: endMinutes, stepMinutes: 30);
}

/// Family bookings: 06:00, 06:15, …, 24:00.
final serviceSlots = clockSlots(startMinutes: 6 * 60, endMinutes: 24 * 60);

/// Availability, including overnight shifts: 00:00, 00:15, …, 23:45.
final daySlots = clockSlots();

/// After-school activities: 07:00, 07:15, …, 21:00.
final extraSlots = clockSlots(startMinutes: 7 * 60, endMinutes: 21 * 60);

/// Urgent bookings start on the half hour, from 08:00 through 21:00.
final urgentStartSlots = clockSlots(startMinutes: 8 * 60, endMinutes: 21 * 60, stepMinutes: 30);

bool urgentStartAllowed(String start) => urgentStartSlots.contains(start);

/// Morning 06:00–14:00, afternoon 14:00–22:00, night 22:00–06:00.
/// Night is listed from 22:00 through 23:45, then 00:00 through 06:00.
List<String> shiftSlots(String shift) {
  switch (shift) {
    case 'tarda':
      return clockSlots(startMinutes: 14 * 60, endMinutes: 22 * 60);
    case 'nit':
      return [
        ...clockSlots(startMinutes: 22 * 60, endMinutes: 23 * 60 + 45),
        ...clockSlots(startMinutes: 0, endMinutes: 6 * 60),
      ];
    default:
      return clockSlots(startMinutes: 6 * 60, endMinutes: 14 * 60);
  }
}

int? _clockMinutes(String hhmm) {
  final parts = hhmm.trim().split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  return hour * 60 + minute;
}

/// Position of [time] inside the shift, so night 00:00 comes after 23:45.
int? shiftMinute(String shift, String time) {
  final slots = shiftSlots(shift);
  if (!slots.contains(time)) return null;
  final minute = _clockMinutes(time);
  if (minute == null) return null;
  if (shift == 'nit' && minute <= 6 * 60) return minute + 24 * 60;
  return minute;
}

bool shiftOrderOk(String shift, String from, String to) {
  final start = shiftMinute(shift, from);
  final end = shiftMinute(shift, to);
  if (start == null || end == null) return false;
  return start < end;
}

/// Keeps the end after the start inside the same shift.
(String, String) orderedShift(String shift, String from, String to, {required bool movedStart}) {
  final slots = shiftSlots(shift);
  final start = slots.contains(from) ? from : slots.first;
  final end = slots.contains(to) ? to : slots.last;
  if (shiftOrderOk(shift, start, end)) return (start, end);
  if (movedStart) {
    final index = slots.indexOf(start);
    if (index >= 0 && index < slots.length - 1) return (start, slots[index + 1]);
    return (slots[slots.length - 2], slots.last);
  }
  final index = slots.indexOf(end);
  if (index > 0) return (slots[index - 1], end);
  return (slots.first, slots[1]);
}

/// "2 h" or "2 h 30 min".
String formatDuration(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (rest == 0) return '$hours h';
  return '$hours h $rest min';
}
