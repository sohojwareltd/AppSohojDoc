import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../models/prescription.dart';

/// Full clinical prescription view: patient, symptoms, findings, tests, medicines.
class PrescriptionDetailScreen extends StatelessWidget {
  const PrescriptionDetailScreen({super.key, required this.record});

  final PrescriptionRecord record;

  static String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFF8FAFB),
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: const Color(0xFFF8FAFB),
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: AppColors.navy.withValues(alpha: 0.9)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'Prescription',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            centerTitle: true,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const _SectionHeader(title: 'Patient', icon: Icons.person_outline_rounded),
                const SizedBox(height: 8),
                _PatientCard(patient: record.patient, issued: _formatDate(record.issuedAt)),
                if (record.diagnosisSummary != null && record.diagnosisSummary!.trim().isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const _SectionHeader(title: 'Diagnosis / impression', icon: Icons.healing_outlined),
                  const SizedBox(height: 8),
                  _TextPanel(text: record.diagnosisSummary!.trim()),
                ],
                const SizedBox(height: 18),
                const _SectionHeader(title: 'Symptoms', icon: Icons.health_and_safety_outlined),
                const SizedBox(height: 8),
                _BulletPanel(items: record.symptoms, emptyLabel: 'None recorded'),
                const SizedBox(height: 18),
                const _SectionHeader(title: 'Clinical findings', icon: Icons.fact_check_outlined),
                const SizedBox(height: 8),
                _BulletPanel(items: record.findings, emptyLabel: 'None recorded'),
                const SizedBox(height: 18),
                const _SectionHeader(title: 'Advised / related tests', icon: Icons.science_outlined),
                const SizedBox(height: 8),
                _BulletPanel(items: record.advisedTests, emptyLabel: 'No tests listed'),
                const SizedBox(height: 18),
                _SectionHeader(
                  title: 'Medicines (${record.medicines.length})',
                  icon: Icons.medication_outlined,
                ),
                const SizedBox(height: 10),
                ...record.medicines.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _MedicineCard(medicine: m),
                    )),
                if (record.followUpNote != null && record.followUpNote!.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const _SectionHeader(title: 'Follow-up', icon: Icons.event_note_outlined),
                  const SizedBox(height: 8),
                  _TextPanel(text: record.followUpNote!.trim()),
                ],
                const SizedBox(height: 20),
                _IssuedFooter(issued: _formatDate(record.issuedAt)),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.teal),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
        ),
      ],
    );
  }
}

class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.patient, required this.issued});

  final PrescriptionPatient patient;
  final String issued;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            patient.name,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
          ),
          if (patient.ageSexLine.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              patient.ageSexLine,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
            ),
          ],
          if (patient.patientId != null && patient.patientId!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'ID: ${patient.patientId}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
            ),
          ],
          if (patient.phone != null && patient.phone!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              patient.phone!,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.teal.withValues(alpha: 0.85)),
              const SizedBox(width: 6),
              Text(
                'Prescription date: $issued',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TextPanel extends StatelessWidget {
  const _TextPanel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.navy.withValues(alpha: 0.92),
              height: 1.5,
              fontSize: 14,
            ),
      ),
    );
  }
}

class _BulletPanel extends StatelessWidget {
  const _BulletPanel({required this.items, required this.emptyLabel});

  final List<String> items;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final use = items.where((e) => e.trim().isNotEmpty).toList();
    if (use.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
        ),
        child: Text(
          emptyLabel,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.muted,
                fontStyle: FontStyle.italic,
                fontSize: 13,
              ),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: use
            .map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.teal,
                            fontWeight: FontWeight.w900,
                            height: 1.45,
                          ),
                    ),
                    Expanded(
                      child: Text(
                        line.trim(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.navy.withValues(alpha: 0.9),
                              height: 1.45,
                              fontSize: 14,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.medicine});

  final PrescriptionMedicine medicine;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.medication_outlined, color: AppColors.teal, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                    ),
                    if (medicine.strength.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        medicine.strength,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _MedRow(icon: Icons.schedule_rounded, label: 'When to take', value: medicine.frequencyDescription),
          _MedRow(icon: Icons.straighten_rounded, label: 'Dose each time', value: medicine.dosePerTime),
          _MedRow(
            icon: Icons.today_outlined,
            label: 'Duration',
            value: '${medicine.durationDays} day${medicine.durationDays == 1 ? '' : 's'}',
          ),
          _MedRow(
            icon: Icons.restaurant_outlined,
            label: 'Meals',
            value: medicine.mealTiming.label,
          ),
          if (medicine.notes != null && medicine.notes!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              medicine.notes!.trim(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.muted,
                    height: 1.45,
                    fontSize: 12.5,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MedRow extends StatelessWidget {
  const _MedRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.muted.withValues(alpha: 0.9)),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.navy,
                      height: 1.4,
                      fontSize: 13,
                    ),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.muted),
                  ),
                  TextSpan(text: value, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IssuedFooter extends StatelessWidget {
  const _IssuedFooter({required this.issued});

  final String issued;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F8F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Record date',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            issued,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
          ),
        ],
      ),
    );
  }
}
