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
    this.sex,
    this.phone,
  });

  final String name;
  final String? patientId;
  final int? ageYears;
  final String? sex;
  final String? phone;

  String get ageSexLine {
    final parts = <String>[];
    if (ageYears != null) parts.add('$ageYears yrs');
    if (sex != null && sex!.isNotEmpty) parts.add(sex!);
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
}

@immutable
class PrescriptionRecord {
  const PrescriptionRecord({
    required this.id,
    required this.patient,
    required this.issuedAt,
    required this.symptoms,
    required this.findings,
    required this.advisedTests,
    required this.medicines,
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
}
