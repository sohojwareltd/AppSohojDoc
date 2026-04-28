import 'package:flutter/foundation.dart';

@immutable
class Chamber {
  const Chamber({
    required this.id,
    required this.name,
    required this.address,
    this.phone,
    this.googleMapsUrl,
    this.distanceLabel,
  });

  final String id;
  final String name;
  final String address;
  final String? phone;
  final String? googleMapsUrl;
  final String? distanceLabel;
}

@immutable
class BookingSlotEstimate {
  const BookingSlotEstimate({
    required this.date,
    required this.estimatedSerial,
    required this.arriveByTime,
    required this.slotLabel,
  });

  final DateTime date;
  final int estimatedSerial;
  final DateTime arriveByTime;
  final String slotLabel;
}
