import 'package:flutter/foundation.dart';

/// How the patient should relate doses to food.
enum PrescriptionMealTiming {
  beforeMeals,
  afterMeals,
  withMeals,
  emptyStomach,
  noSpecificRelation,
}

extension PrescriptionMealTimingLabel on PrescriptionMealTiming {
  String get label => switch (this) {
        PrescriptionMealTiming.beforeMeals => 'Before meals',
        PrescriptionMealTiming.afterMeals => 'After meals',
        PrescriptionMealTiming.withMeals => 'With meals',
        PrescriptionMealTiming.emptyStomach => 'Empty stomach',
        PrescriptionMealTiming.noSpecificRelation => 'No meal relation',
      };
}

@immutable
class PrescriptionPatient {
  const PrescriptionPatient({
    required this.name,
    this.patientId,
    this.ageYears,
    String? gender,
    @Deprecated('Use gender instead') String? sex,
    this.phone,
  }) : gender = gender ?? sex;

  final String name;
  final String? patientId;
  final int? ageYears;
  final String? gender;
  final String? phone;

  @Deprecated('Use gender instead')
  String? get sex => gender;

  bool get hasPhone => phone != null && phone!.trim().isNotEmpty;

  String get displayName {
    final trimmed = name.trim();
    return trimmed.isEmpty ? 'Patient' : trimmed;
  }

  String get ageSexLine {
    final parts = <String>[];
    if (ageYears != null) parts.add('$ageYears yrs');
    if (gender != null && gender!.trim().isNotEmpty) parts.add(gender!.trim());
    return parts.join(' · ');
  }
}

@immutable
class PrescriptionMedicine {
  const PrescriptionMedicine({
    required this.name,
    required this.strength,
    required this.dosePerTime,
    required this.frequencyDescription,
    required this.durationDays,
    required this.mealTiming,
    this.notes,
  });

  final String name;
  final String strength;
  /// e.g. "1 tablet", "10 ml"
  final String dosePerTime;
  /// e.g. "3 times daily", "Once at night"
  final String frequencyDescription;
  final int durationDays;
  final PrescriptionMealTiming mealTiming;
  final String? notes;

  bool get hasStrength => strength.trim().isNotEmpty;
  bool get hasNotes => notes != null && notes!.trim().isNotEmpty;

  String get durationLabel => '$durationDays day${durationDays == 1 ? '' : 's'}';
}

@immutable
class PrescriptionRecord {
  const PrescriptionRecord({
    required this.id,
    required this.patient,
    required this.issuedAt,
    this.symptoms = const [],
    this.findings = const [],
    this.advisedTests = const [],
    this.medicines = const [],
    this.diagnosisSummary,
    this.followUpNote,
  });

  final String id;
  final PrescriptionPatient patient;
  final DateTime issuedAt;
  final List<String> symptoms;
  final List<String> findings;
  final List<String> advisedTests;
  final List<PrescriptionMedicine> medicines;
  final String? diagnosisSummary;
  final String? followUpNote;

  bool get hasFollowUp =>
      followUpNote != null && followUpNote!.trim().isNotEmpty;

  String get primarySymptom {
    for (final line in symptoms) {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return 'Clinical prescription';
  }
}
