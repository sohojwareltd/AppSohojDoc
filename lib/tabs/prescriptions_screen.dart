import 'package:flutter/material.dart';

import '../api/auth_repository.dart';
import '../api/medicare_api.dart';
import '../api/prescription_mapper.dart';
import '../app_colors.dart';
import '../models/prescription.dart';
import 'prescription_detail_screen.dart';

class PrescriptionsScreen extends StatefulWidget {
  const PrescriptionsScreen({super.key});

  @override
  State<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends State<PrescriptionsScreen> {
  static final List<PrescriptionRecord> _samples = [
    PrescriptionRecord(
      id: 'rx-001',
      patient: const PrescriptionPatient(
        name: 'Rafiqul Islam',
        patientId: 'SD-20418',
        ageYears: 42,
        sex: 'Male',
        phone: '+880 1712‑******',
      ),
      issuedAt: DateTime(2026, 4, 18),
      diagnosisSummary: 'Acute upper respiratory infection — likely viral; mild dehydration.',
      symptoms: const [
        'Low‑grade fever for 4 days',
        'Sore throat and dry cough',
        'Body ache and fatigue',
      ],
      findings: const [
        'Throat mildly erythematous, no exudate',
        'Chest clear on auscultation',
        'Vitals stable; afebrile at visit',
      ],
      advisedTests: const [
        'CBC if fever persists beyond 48 h after starting care',
        'COVID‑19 rapid antigen if workplace requires clearance',
      ],
      medicines: const [
        PrescriptionMedicine(
          name: 'Paracetamol',
          strength: '500 mg tablet',
          dosePerTime: '1 tablet',
          frequencyDescription: 'Up to 3 times daily as needed for fever or pain',
          durationDays: 5,
          mealTiming: PrescriptionMealTiming.afterMeals,
        ),
        PrescriptionMedicine(
          name: 'Oral rehydration salts (ORS)',
          strength: 'Sachet per protocol',
          dosePerTime: '200 ml after each loose motion',
          frequencyDescription: 'After every loose stool; otherwise 2–3 times daily',
          durationDays: 3,
          mealTiming: PrescriptionMealTiming.noSpecificRelation,
          notes: 'Stop if vomiting worsens; seek care if unable to keep fluids down.',
        ),
      ],
      followUpNote: 'Review in 5 days if not improving, or earlier if breathing difficulty or high fever.',
    ),
    PrescriptionRecord(
      id: 'rx-002',
      patient: const PrescriptionPatient(
        name: 'Nusrat Jahan',
        patientId: 'SD-18902',
        ageYears: 28,
        sex: 'Female',
      ),
      issuedAt: DateTime(2026, 4, 8),
      diagnosisSummary: 'Acute bacterial sinusitis — short course antibiotic.',
      symptoms: const [
        'Facial pressure and purulent nasal discharge > 7 days',
        'Headache worse on bending forward',
      ],
      findings: const [
        'Tenderness over maxillary sinuses',
        'Nasal mucosa edematous; middle meatus congestion',
      ],
      advisedTests: const [
        'None routinely; imaging only if complications suspected',
      ],
      medicines: const [
        PrescriptionMedicine(
          name: 'Azithromycin',
          strength: '500 mg tablet',
          dosePerTime: '1 tablet',
          frequencyDescription: 'Once daily',
          durationDays: 3,
          mealTiming: PrescriptionMealTiming.beforeMeals,
          notes: 'Complete the 3‑day course even if you feel better.',
        ),
        PrescriptionMedicine(
          name: 'Saline nasal spray',
          strength: '0.9% isotonic',
          dosePerTime: '2–3 sprays per nostril',
          frequencyDescription: '4–6 times daily',
          durationDays: 14,
          mealTiming: PrescriptionMealTiming.noSpecificRelation,
        ),
      ],
      followUpNote: 'ENT follow‑up if symptoms persist after finishing antibiotics.',
    ),
    PrescriptionRecord(
      id: 'rx-003',
      patient: const PrescriptionPatient(
        name: 'Ayesha Khan',
        patientId: 'SD-22190',
        ageYears: 55,
        sex: 'Female',
        phone: '+880 1911‑******',
      ),
      issuedAt: DateTime(2026, 3, 1),
      diagnosisSummary: 'Vitamin D insufficiency on recent labs.',
      symptoms: const ['Generalized tiredness', 'Muscle cramps'],
      findings: const ['25‑OH vitamin D below target on lab from 22 Feb 2026'],
      advisedTests: const [
        'Repeat 25‑OH vitamin D in 8–12 weeks after supplementation',
      ],
      medicines: const [
        PrescriptionMedicine(
          name: 'Cholecalciferol (Vitamin D3)',
          strength: '2000 IU softgel',
          dosePerTime: '1 softgel',
          frequencyDescription: 'Once daily',
          durationDays: 90,
          mealTiming: PrescriptionMealTiming.withMeals,
          notes: 'Best absorbed with a meal containing some fat.',
        ),
      ],
    ),
  ];

  List<PrescriptionRecord> _records = [];
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final raw = await MedicareApi().prescriptions(page: 1);
      final list = raw['prescriptions'] as List<dynamic>? ?? [];
      final mapped = list
          .map((e) => prescriptionFromApi(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (!mounted) return;
      setState(() {
        _records = mapped;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _records = List.from(_samples);
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final display = _records.isNotEmpty ? _records : _samples;
    return ColoredBox(
      color: const Color(0xFFF8FAFB),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 6),
              child: Text(
                'Prescriptions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      letterSpacing: -0.4,
                    ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Text(
                'Prescriptions from your visits appear here. Pull to refresh when online.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                      height: 1.45,
                      fontSize: 13,
                    ),
              ),
            ),
          ),
          if (_loading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
              sliver: SliverList.separated(
                itemCount: display.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final record = display[index];
                  return _PrescriptionListCard(
                    record: record,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PrescriptionDetailScreen(record: record),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PrescriptionListCard extends StatelessWidget {
  const _PrescriptionListCard({required this.record, required this.onTap});

  final PrescriptionRecord record;
  final VoidCallback onTap;

  static String _shortDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final symptomPreview = record.symptoms.isNotEmpty ? record.symptoms.first : 'Clinical prescription';
    final medCount = record.medicines.length;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.teal.withValues(alpha: 0.2)),
                    ),
                    child: Icon(Icons.assignment_outlined, color: AppColors.teal, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.patient.name,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                height: 1.2,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${record.patient.ageSexLine.isEmpty ? 'Patient' : record.patient.ageSexLine}'
                          '${record.patient.patientId != null && record.patient.patientId!.isNotEmpty ? ' · ${record.patient.patientId}' : ''}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          symptomPreview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.navy.withValues(alpha: 0.85),
                                height: 1.4,
                                fontSize: 13,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: AppColors.muted.withValues(alpha: 0.45)),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Chip(icon: Icons.medication_outlined, label: '$medCount medicine${medCount == 1 ? '' : 's'}'),
                  _Chip(icon: Icons.science_outlined, label: '${record.advisedTests.length} test note${record.advisedTests.length == 1 ? '' : 's'}'),
                  _Chip(icon: Icons.event_rounded, label: _shortDate(record.issuedAt)),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider.withValues(alpha: 0.75)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Issued ${_shortDate(record.issuedAt)}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap for symptoms, findings, tests, and full medicine instructions',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.lightTealSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.teal),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                ),
          ),
        ],
      ),
    );
  }
}
