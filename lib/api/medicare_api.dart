import 'package:dio/dio.dart';

import '../booking/booking_models.dart';
import 'auth_repository.dart';

/// Public booking + authenticated patient endpoints.
class MedicareApi {
  MedicareApi({Dio? dio}) : _dio = dio ?? AuthRepository.instance.client.dio;

  final Dio _dio;

  Future<List<Chamber>> fetchChambers() async {
    final res = await _dio.get<Map<String, dynamic>>('/public/chambers');
    final list = res.data?['chambers'] as List<dynamic>? ?? [];
    return list.map((e) {
      final m = e as Map<String, dynamic>;
      final id = m['id'];
      return Chamber(
        id: id?.toString() ?? '',
        name: m['name'] as String? ?? '',
        address: (m['location'] as String?) ?? '',
        phone: m['phone'] as String?,
        googleMapsUrl: m['google_maps_url'] as String?,
        distanceLabel: null,
      );
    }).toList();
  }

  Future<({List<int> closedWeekdays, List<Map<String, String>> ranges})> fetchUnavailableRanges(
    String? chamberId,
  ) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/public/unavailable-ranges',
      queryParameters: {
        if (chamberId != null && chamberId.isNotEmpty) 'chamber_id': chamberId,
      },
    );
    final data = res.data ?? {};
    final closed = (data['closed_weekdays'] as List<dynamic>? ?? [])
        .map((e) => (e as num).toInt())
        .toList();
    final ranges = (data['ranges'] as List<dynamic>? ?? [])
        .map((e) {
          final m = e as Map<String, dynamic>;
          return {
            'start_date': m['start_date']?.toString() ?? '',
            'end_date': m['end_date']?.toString() ?? '',
          };
        })
        .toList();
    return (closedWeekdays: closed, ranges: ranges);
  }

  Future<List<String>> fetchSlotsForDate(String dateYmd, String? chamberId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/public/slots/$dateYmd',
      queryParameters: {
        if (chamberId != null && chamberId.isNotEmpty) 'chamber_id': chamberId,
      },
    );
    final slots = res.data?['slots'] as List<dynamic>? ?? [];
    return slots.map((e) => e.toString()).toList();
  }

  Future<({int serial, String estimatedTimeHm})> fetchBookingPreview({
    required String dateYmd,
    String? chamberId,
    String? timeHm,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/public/booking-preview',
      queryParameters: {
        'date': dateYmd,
        if (timeHm != null && timeHm.isNotEmpty) 'time': timeHm,
        if (chamberId != null && chamberId.isNotEmpty) 'chamber_id': chamberId,
      },
    );
    final data = res.data ?? {};
    final serial = (data['serial_no'] as num?)?.toInt() ?? 1;
    final et = data['estimated_time']?.toString() ?? '09:00';
    return (serial: serial, estimatedTimeHm: et);
  }

  Future<Map<String, dynamic>> bookAppointment({
    required String name,
    required String phone,
    String? email,
    required String dateYmd,
    String? timeHm,
    String? symptoms,
    String? notes,
    String? chamberId,
    int? age,
    String? gender,
    String? address,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/public/book-appointment',
      data: {
        'name': name.trim(),
        'phone': phone.trim(),
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        'date': dateYmd,
        if (timeHm != null && timeHm.isNotEmpty) 'time': timeHm,
        if (symptoms != null && symptoms.isNotEmpty) 'symptoms': symptoms,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
        if (chamberId != null && chamberId.isNotEmpty) 'chamber_id': int.tryParse(chamberId),
        if (age != null) 'age': age,
        if (gender != null && gender.isNotEmpty) 'gender': gender,
        if (address != null && address.isNotEmpty) 'address': address,
      },
    );
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> dashboardMobile() async {
    final res = await _dio.get<Map<String, dynamic>>('/patient/dashboard-mobile');
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> appointmentsMobile() async {
    final res = await _dio.get<Map<String, dynamic>>('/patient/appointments-mobile');
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> appointmentDetail(String appointmentId) async {
    final res = await _dio.get<Map<String, dynamic>>('/patient/appointments/$appointmentId');
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> prescriptions({int page = 1, int perPage = 15}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/patient/prescriptions',
      queryParameters: {'page': page, 'per_page': perPage},
    );
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> prescriptionDetail(int id) async {
    final res = await _dio.get<Map<String, dynamic>>('/patient/prescriptions/$id');
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> patientProfile() async {
    final res = await _dio.get<Map<String, dynamic>>('/patient/profile');
    return res.data ?? {};
  }

  Future<void> updatePatientProfile(Map<String, dynamic> body) async {
    await _dio.put<void>('/patient/profile', data: body);
  }

  Future<List<Map<String, dynamic>>> prescriptionReports(int prescriptionId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/patient/prescriptions/$prescriptionId/reports',
    );
    final list = res.data?['reports'] as List<dynamic>? ?? [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> uploadPrescriptionReport(
    int prescriptionId, {
    required List<int> bytes,
    required String filename,
    String? note,
  }) async {
    final form = FormData.fromMap({
      'report_file': MultipartFile.fromBytes(bytes, filename: filename),
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
    final res = await _dio.post<Map<String, dynamic>>(
      '/patient/prescriptions/$prescriptionId/reports',
      data: form,
    );
    return res.data ?? {};
  }
}
