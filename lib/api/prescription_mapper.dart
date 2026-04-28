import '../models/prescription.dart';

String stripHtml(String? html) {
  if (html == null || html.isEmpty) return '';
  return html
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

List<String> singleOrEmpty(String? text) {
  final s = stripHtml(text);
  if (s.isEmpty) return const [];
  return [s];
}

int? _toInt(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

PrescriptionRecord prescriptionFromApi(Map<String, dynamic> p) {
  final id = p['id']?.toString() ?? '';
  final patient = PrescriptionPatient(
    name: p['patient_name']?.toString() ?? 'Patient',
    ageYears: _toInt(p['patient_age']),
    gender: p['patient_gender']?.toString(),
    phone: p['patient_contact']?.toString(),
  );
  final created = p['created_at']?.toString();
  DateTime issuedAt = DateTime.now();
  if (created != null && created.isNotEmpty) {
    issuedAt = DateTime.tryParse(created.replaceFirst(' ', 'T')) ?? DateTime.now();
  }
  final medText = stripHtml(p['medications']?.toString());
  final medicines = <PrescriptionMedicine>[
    PrescriptionMedicine(
      name: 'Medications & instructions',
      strength: '',
      dosePerTime: '',
      frequencyDescription: medText.isEmpty ? '—' : medText,
      durationDays: 0,
      mealTiming: PrescriptionMealTiming.noSpecificRelation,
    ),
  ];
  final next = p['next_visit_date']?.toString();
  return PrescriptionRecord(
    id: id,
    patient: patient,
    issuedAt: issuedAt,
    symptoms: singleOrEmpty(p['diagnosis']?.toString()),
    findings: const [],
    advisedTests: singleOrEmpty(p['tests']?.toString()),
    medicines: medicines,
    diagnosisSummary: stripHtml(p['diagnosis']?.toString()).isEmpty ? null : stripHtml(p['diagnosis']?.toString()),
    followUpNote: (next != null && next.isNotEmpty) ? 'Next visit: $next' : null,
  );
}
