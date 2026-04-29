import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/auth_repository.dart';
import '../api/medicare_api.dart';
import '../app_colors.dart';
import '../api/prescription_mapper.dart';
import '../responsive_layout.dart';
import '../tabs/prescription_detail_screen.dart';

enum VisitPhase { upcoming, completed, cancelled }

VisitPhase _visitPhaseFromLabel(String? label) {
  final s = label?.toLowerCase() ?? '';
  if (s.contains('cancel')) return VisitPhase.cancelled;
  if (s.contains('complet')) return VisitPhase.completed;
  return VisitPhase.upcoming;
}

DateTime _parseAppointmentStart(String? dateStr, String? timeHm) {
  if (dateStr == null || dateStr.isEmpty) {
    return DateTime.now();
  }
  final dp = dateStr.split('-');
  final y = int.tryParse(dp[0]) ?? DateTime.now().year;
  final mo = int.tryParse(dp.length > 1 ? dp[1] : '1') ?? 1;
  final da = int.tryParse(dp.length > 2 ? dp[2] : '1') ?? 1;
  final t = timeHm ?? '09:00';
  final tp = t.split(':');
  final hh = int.tryParse(tp.isNotEmpty ? tp[0] : '9') ?? 9;
  final mm = int.tryParse(tp.length > 1 ? tp[1] : '0') ?? 0;
  return DateTime(y, mo, da, hh, mm);
}

int? _toInt(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

CareVisit careVisitFromMobile(Map<String, dynamic> a) {
  final chamber = a['chamber'] as Map<String, dynamic>? ?? {};
  final labsCount = _toInt(a['labs_count']) ?? 0;
  final rxCount =
      _toInt(a['prescriptions_count']) ??
      (_toInt(a['has_prescription']) != null
          ? (_toInt(a['has_prescription'])! > 0 ? 1 : 0)
          : (a['has_prescription'] == true ? 1 : 0));
  final prescriptionMap = a['prescription'] as Map<String, dynamic>?;
  final prescriptionId =
      _toInt(a['prescription_id']) ??
      _toInt(a['rx_id']) ??
      _toInt(prescriptionMap?['id']);
  final labs = <CareLabLine>[
    if (labsCount > 0)
      CareLabLine(
        name: '$labsCount lab item(s)',
        status: 'Linked to this visit',
      ),
  ];
  final effectiveRxCount = rxCount > 0 || prescriptionId != null ? 1 : 0;
  final rx = <CareRxLine>[
    if (effectiveRxCount > 0)
      CareRxLine(
        medicine: 'Prescription',
        note: (a['title'] as String?) ?? '',
        prescriptionId: prescriptionId,
      ),
  ];
  return CareVisit(
    id: a['id']?.toString() ?? '',
    start: _parseAppointmentStart(a['date'] as String?, a['time'] as String?),
    specialty: a['specialty'] as String? ?? 'General Medicine',
    chamberName: chamber['name'] as String? ?? '',
    chamberAddress: chamber['location'] as String? ?? '',
    serialLabel: a['serial_no']?.toString() ?? '—',
    phase: _visitPhaseFromLabel(a['status_label'] as String?),
    visitType: a['title'] as String? ?? 'Appointment',
    labs: labs,
    prescriptions: rx,
  );
}

/// One visit with labs and prescriptions tied to it (demo — replace with API models).
class CareVisit {
  const CareVisit({
    required this.id,
    required this.start,
    required this.specialty,
    required this.chamberName,
    required this.chamberAddress,
    required this.serialLabel,
    required this.phase,
    required this.visitType,
    required this.labs,
    required this.prescriptions,
  });

  final String id;
  final DateTime start;
  final String specialty;
  final String chamberName;
  final String chamberAddress;
  final String serialLabel;
  final VisitPhase phase;
  final String visitType;
  final List<CareLabLine> labs;
  final List<CareRxLine> prescriptions;

  String get dateHeading {
    const w = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${w[start.weekday - 1]}, ${start.day} ${m[start.month - 1]} ${start.year}';
  }

  String get timeLine {
    final h = start.hour;
    final min = start.minute.toString().padLeft(2, '0');
    final ap = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:$min $ap';
  }

  static List<CareVisit> demoVisits() {
    final now = DateTime.now();
    return [
      CareVisit(
        id: 'v1',
        start: now.add(const Duration(days: 2, hours: 2)),
        specialty: 'General Medicine',
        chamberName: 'MediCare Chamber — Dhanmondi',
        chamberAddress: 'House 12, Road 7, Dhanmondi, Dhaka',
        serialLabel: '12',
        phase: VisitPhase.upcoming,
        visitType: 'Follow-up & chronic care review',
        labs: const [
          CareLabLine(name: 'Lipid profile', status: 'Suggested before visit'),
          CareLabLine(name: 'HbA1c', status: 'Suggested before visit'),
        ],
        prescriptions: const [
          CareRxLine(
            medicine: 'Paracetamol 500 mg',
            note: 'To be confirmed after visit if needed',
          ),
        ],
      ),
      CareVisit(
        id: 'v2',
        start: now.subtract(const Duration(days: 5)),
        specialty: 'ENT',
        chamberName: 'MediCare Chamber — Dhanmondi',
        chamberAddress: 'House 12, Road 7, Dhanmondi, Dhaka',
        serialLabel: '08',
        phase: VisitPhase.completed,
        visitType: 'Sore throat & hearing check',
        labs: const [
          CareLabLine(name: 'CBC & CRP', status: 'Uploaded · reviewed'),
        ],
        prescriptions: const [
          CareRxLine(
            medicine: 'Azithromycin 500 mg',
            note: '3-day course · completed',
          ),
          CareRxLine(medicine: 'Saline nasal spray', note: 'As needed'),
        ],
      ),
      CareVisit(
        id: 'v3',
        start: now.subtract(const Duration(days: 28)),
        specialty: 'General Medicine',
        chamberName: 'MediCare Chamber — Uttara',
        chamberAddress: 'Sector 7, Jasimuddin Ave, Uttara',
        serialLabel: '21',
        phase: VisitPhase.completed,
        visitType: 'Annual check-up',
        labs: const [
          CareLabLine(name: 'Lipid profile', status: 'Done at partner lab'),
          CareLabLine(name: 'TSH, FT4', status: 'Results on file'),
        ],
        prescriptions: const [
          CareRxLine(
            medicine: 'Vitamin D3 2000 IU',
            note: 'Daily · refill available',
          ),
        ],
      ),
      CareVisit(
        id: 'v4',
        start: now.subtract(const Duration(days: 40)),
        specialty: 'ENT',
        chamberName: 'MediCare Women & Child — Banani',
        chamberAddress: 'Road 11, Banani, Dhaka',
        serialLabel: '—',
        phase: VisitPhase.cancelled,
        visitType: 'Routine review',
        labs: const [],
        prescriptions: const [],
      ),
    ];
  }
}

class CareLabLine {
  const CareLabLine({required this.name, required this.status});

  final String name;
  final String status;
}

class CareRxLine {
  const CareRxLine({required this.medicine, required this.note, this.prescriptionId});

  final String medicine;
  final String note;
  final int? prescriptionId;
}

/// Lists all appointments; tap a row for labs & prescriptions for that visit.
class AllAppointmentsScreen extends StatefulWidget {
  const AllAppointmentsScreen({super.key});

  @override
  State<AllAppointmentsScreen> createState() => _AllAppointmentsScreenState();
}

class _AllAppointmentsScreenState extends State<AllAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  List<CareVisit> _visits = [];
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final raw = await MedicareApi().appointmentsMobile();
      final ap = raw['appointments'] as Map<String, dynamic>?;
      final up = (ap?['upcoming'] as List<dynamic>? ?? [])
          .map((e) => careVisitFromMobile(Map<String, dynamic>.from(e as Map)))
          .toList();
      final past = (ap?['past_cancelled'] as List<dynamic>? ?? [])
          .map((e) => careVisitFromMobile(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (!mounted) return;
      setState(() {
        _visits = [...up, ...past];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _visits = CareVisit.demoVisits();
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
    }
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  List<CareVisit> _filtered(VisitPhase? phase) {
    if (phase == VisitPhase.upcoming) {
      return _visits.where((v) => v.phase == VisitPhase.upcoming).toList();
    }
    return _visits.where((v) => v.phase != VisitPhase.upcoming).toList();
  }

  void _openDetail(CareVisit v) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppointmentVisitDetailScreen(visit: v),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.white,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFB),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: AppColors.navy.withValues(alpha: 0.9),
            ),
          ),
          title: Text(
            'Appointments',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
          bottom: TabBar(
            controller: _tab,
            isScrollable: ResponsiveLayout.isTablet(context),
            labelColor: AppColors.teal,
            unselectedLabelColor: AppColors.muted,
            indicatorColor: AppColors.teal,
            indicatorWeight: 2.5,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'Past & cancelled'),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveLayout.maxContentWidth(context),
            ),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tab,
                    children: [
                      _VisitList(
                        visits: _filtered(VisitPhase.upcoming),
                        emptyMessage: 'No upcoming visits.',
                        onTapVisit: _openDetail,
                      ),
                      _VisitList(
                        visits: _filtered(null),
                        emptyMessage: 'No past visits yet.',
                        onTapVisit: _openDetail,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _VisitList extends StatelessWidget {
  const _VisitList({
    required this.visits,
    required this.emptyMessage,
    required this.onTapVisit,
  });

  final List<CareVisit> visits;
  final String emptyMessage;
  final void Function(CareVisit) onTapVisit;

  @override
  Widget build(BuildContext context) {
    final horizontal = ResponsiveLayout.horizontalPadding(context);
    if (visits.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            emptyMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.muted,
              height: 1.45,
            ),
          ),
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        horizontal,
        14,
        horizontal,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: visits.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final v = visits[i];
        return _VisitSummaryCard(visit: v, onTap: () => onTapVisit(v));
      },
    );
  }
}

class _VisitSummaryCard extends StatelessWidget {
  const _VisitSummaryCard({required this.visit, required this.onTap});

  final CareVisit visit;
  final VoidCallback onTap;

  String get _phaseLabel {
    return switch (visit.phase) {
      VisitPhase.upcoming => 'Upcoming',
      VisitPhase.completed => 'Completed',
      VisitPhase.cancelled => 'Cancelled',
    };
  }

  Color get _phaseColor {
    return switch (visit.phase) {
      VisitPhase.upcoming => AppColors.teal,
      VisitPhase.completed => AppColors.success,
      VisitPhase.cancelled => AppColors.muted,
    };
  }

  @override
  Widget build(BuildContext context) {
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
            border: Border.all(
              color: AppColors.divider.withValues(alpha: 0.88),
            ),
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
                      color: AppColors.lightTealSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.lightTeal),
                    ),
                    child: Icon(
                      Icons.event_rounded,
                      color: AppColors.teal,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          visit.dateHeading,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${visit.timeLine} · Serial ${visit.serialLabel}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _phaseColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _phaseLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: _phaseColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                visit.visitType,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              Text(
                '${visit.specialty} · ${visit.chamberName}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.science_outlined,
                    size: 16,
                    color: AppColors.muted.withValues(alpha: 0.85),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${visit.labs.length} lab${visit.labs.length == 1 ? '' : 's'}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.medication_outlined,
                    size: 16,
                    color: AppColors.muted.withValues(alpha: 0.85),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${visit.prescriptions.length} Rx',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'View',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.teal,
                    size: 22,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full detail for one visit: labs and prescriptions linked to this appointment.
class AppointmentVisitDetailScreen extends StatefulWidget {
  const AppointmentVisitDetailScreen({super.key, required this.visit});

  final CareVisit visit;

  @override
  State<AppointmentVisitDetailScreen> createState() =>
      _AppointmentVisitDetailScreenState();
}

class _AppointmentVisitDetailScreenState extends State<AppointmentVisitDetailScreen> {
  int? _openingPrescriptionId;

  static int? _toInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  Future<int?> _resolvePrescriptionId(CareRxLine line) async {
    if (line.prescriptionId != null) return line.prescriptionId;
    final appointmentId = widget.visit.id.trim();
    if (appointmentId.isEmpty) return null;
    final body = await MedicareApi().appointmentDetail(appointmentId);
    final appointment = body['appointment'] as Map<String, dynamic>?;
    return _toInt(appointment?['prescription_id']);
  }

  Future<void> _openPrescription(CareRxLine line) async {
    final id = await _resolvePrescriptionId(line);
    if (id == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prescription is not linked yet.')),
      );
      return;
    }
    setState(() => _openingPrescriptionId = id);
    try {
      final body = await MedicareApi().prescriptionDetail(id);
      final raw = body['prescription'] as Map<String, dynamic>?;
      if (raw == null) {
        throw Exception('Prescription not found');
      }
      final record = prescriptionFromApi(raw);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PrescriptionDetailScreen(record: record),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
    } finally {
      if (mounted) setState(() => _openingPrescriptionId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final horizontal = ResponsiveLayout.horizontalPadding(context);
    final visit = widget.visit;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.white,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFB),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: AppColors.navy.withValues(alpha: 0.9),
            ),
          ),
          title: Text(
            'Visit details',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 24 + bottom),
          children: [
            _SectionCard(
              title: 'Appointment',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailRow(
                    context,
                    'When',
                    '${visit.dateHeading} · ${visit.timeLine}',
                  ),
                  _detailRow(context, 'Serial', visit.serialLabel),
                  _detailRow(context, 'Specialty', visit.specialty),
                  _detailRow(context, 'Chamber', visit.chamberName),
                  Text(
                    visit.chamberAddress,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                      height: 1.4,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _detailRow(context, 'Reason', visit.visitType),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SectionCard(
              title: 'Lab tests for this visit',
              child: visit.labs.isEmpty
                  ? Text(
                      'No lab orders linked to this appointment.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                        height: 1.45,
                      ),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < visit.labs.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 18,
                              color: AppColors.divider.withValues(alpha: 0.75),
                            ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.biotech_outlined,
                                size: 20,
                                color: AppColors.teal.withValues(alpha: 0.9),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      visit.labs[i].name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: AppColors.navy,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      visit.labs[i].status,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.muted,
                                            fontSize: 12.5,
                                            height: 1.35,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 14),
            _SectionCard(
              title: 'Prescriptions from this visit',
              child: visit.prescriptions.isEmpty
                  ? Text(
                      'No prescriptions recorded for this appointment.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                        height: 1.45,
                      ),
                    )
                  : Column(
                      children: [
                        for (
                          var i = 0;
                          i < visit.prescriptions.length;
                          i++
                        ) ...[
                          if (i > 0)
                            Divider(
                              height: 18,
                              color: AppColors.divider.withValues(alpha: 0.75),
                            ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.medication_liquid_outlined,
                                size: 20,
                                color: AppColors.teal.withValues(alpha: 0.9),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: _openingPrescriptionId == null
                                      ? () => _openPrescription(visit.prescriptions[i])
                                      : null,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          visit.prescriptions[i].medicine,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: AppColors.navy,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 14,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          visit.prescriptions[i].note,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: AppColors.muted,
                                                fontSize: 12.5,
                                                height: 1.35,
                                              ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.open_in_new_rounded,
                                              size: 14,
                                              color: AppColors.teal.withValues(alpha: 0.9),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _openingPrescriptionId == visit.prescriptions[i].prescriptionId
                                                  ? 'Opening...'
                                                  : 'Open prescription',
                                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                    color: AppColors.teal,
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 11.5,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tap a prescription row to open the full prescription details.',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.muted,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _detailRow(BuildContext context, String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              k,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.muted,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w900,
              fontSize: 15,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
