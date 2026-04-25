import 'booking_models.dart';

/// Laravel / Carbon style: 0 = Sunday … 6 = Saturday. Dart: Mon=1 … Sun=7.
int weekdayToApiClosedIndex(DateTime d) => d.weekday == DateTime.sunday ? 0 : d.weekday;

String dateToYmd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

BookingSlotEstimate estimateFromApiPreview(DateTime date, int serial, String timeHm) {
  final parts = timeHm.split(':');
  final hh = int.tryParse(parts.isNotEmpty ? parts[0] : '9') ?? 9;
  final mm = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
  final day = DateTime(date.year, date.month, date.day);
  final arrive = DateTime(day.year, day.month, day.day, hh, mm);
  return BookingSlotEstimate(
    date: day,
    estimatedSerial: serial,
    arriveByTime: arrive,
    slotLabel: 'Estimated arrival',
  );
}

bool isDateUnavailableForBooking({
  required DateTime day,
  required Set<int> closedWeekdaysApi,
  required List<({DateTime start, DateTime end})> unavailableRanges,
}) {
  final today = DateTime.now();
  final startOfToday = DateTime(today.year, today.month, today.day);
  final d0 = DateTime(day.year, day.month, day.day);
  if (d0.isBefore(startOfToday)) return true;
  if (closedWeekdaysApi.contains(weekdayToApiClosedIndex(d0))) return true;
  for (final r in unavailableRanges) {
    if (!d0.isBefore(r.start) && !d0.isAfter(r.end)) return true;
  }
  return false;
}

BookingSlotEstimate estimateSlotForDate(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  final serial = 6 + (date.day % 10) + (date.month % 3);
  final capped = serial.clamp(4, 22);
  final base = DateTime(day.year, day.month, day.day, 9, 0);
  final arrive = base.add(Duration(minutes: (capped - 1) * 11));
  return BookingSlotEstimate(
    date: day,
    estimatedSerial: capped,
    arriveByTime: arrive,
    slotLabel: 'Morning session',
  );
}

String formatTime12(DateTime t) {
  final h = t.hour;
  final m = t.minute.toString().padLeft(2, '0');
  final ap = h >= 12 ? 'PM' : 'AM';
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:$m $ap';
}

String formatFullDate(DateTime d) {
  const w = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${w[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
}
