import 'dart:async';

import 'package:flutter/material.dart';

import 'api/auth_repository.dart';
import 'api/medicare_api.dart';
import 'api/prescription_mapper.dart';
import 'app_colors.dart';
import 'appointments/all_appointments_screen.dart';
import 'notifications_screen.dart';
import 'tabs/prescription_detail_screen.dart';

/// Main home tab: greeting, next visit countdown, tips, location, recent Rx & labs.
class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key, this.userName = 'Fatima'});

  final String userName;

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  var _loading = true;
  String _tip = 'A short walk after meals can help steady your energy through the afternoon.';
  String _subtitle = 'Here is a calm snapshot of your care today.';
  String _chamberName = '';
  String _chamberAddress = '';
  var _hasAppt = false;
  DateTime _appointmentStart = DateTime.now();
  String _serialStr = '—';
  int? _recentRxId;
  String _rxTitle = 'Your prescription';
  String _rxSubtitle = 'No recent prescriptions';
  String _labName = 'Lab reports';
  String _labDate = '';
  String _labStatus = '';
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _loading = true);
    try {
      final raw = await MedicareApi().dashboardMobile();
      final dash = raw['dashboard'] as Map<String, dynamic>?;
      if (dash != null) {
        final g = dash['greeting'] as Map<String, dynamic>?;
        if (g != null) {
          _subtitle = g['subtitle'] as String? ?? _subtitle;
        }
        final tip = dash['daily_tip'] as Map<String, dynamic>?;
        if (tip != null) {
          _tip = tip['text'] as String? ?? _tip;
        }
        final yc = dash['your_chamber'] as Map<String, dynamic>?;
        if (yc != null) {
          _chamberName = yc['name'] as String? ?? '';
          _chamberAddress = yc['location'] as String? ?? '';
        }
        final up = dash['upcoming_appointment'] as Map<String, dynamic>?;
        if (up != null && up['appointment_at'] != null) {
          final at = DateTime.tryParse(up['appointment_at'] as String);
          if (at != null) {
            _hasAppt = true;
            _appointmentStart = at;
            _serialStr = up['serial_no']?.toString() ?? '—';
          }
        } else {
          _hasAppt = false;
        }
        final rx = dash['recent_prescription'] as Map<String, dynamic>?;
        if (rx != null) {
          _recentRxId = (rx['id'] as num?)?.toInt();
          _rxTitle = 'Prescription #${rx['id']}';
          final sum = rx['summary'] as String?;
          final issued = rx['issued_at'] as String?;
          _rxSubtitle = [
            if (sum != null && sum.isNotEmpty) sum,
            if (issued != null && issued.isNotEmpty) 'Issued $issued',
          ].join(' · ');
          if (_rxSubtitle.isEmpty) _rxSubtitle = 'Tap to view';
        }
        final lab = dash['recent_test_result'] as Map<String, dynamic>?;
        if (lab != null) {
          _labName = lab['name'] as String? ?? _labName;
          _labDate = lab['uploaded_at'] as String? ?? '';
          _labStatus = lab['status'] as String? ?? '';
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AuthRepository.instance.readableError(e))),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  static String _weekdayLong(DateTime d) {
    const names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return names[d.weekday - 1];
  }

  static String _fmtTime12(DateTime d) {
    final h = d.hour;
    final m = d.minute.toString().padLeft(2, '0');
    final ap = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:$m $ap';
  }

  static String _monthYear(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[d.month - 1]} ${d.year}';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Duration get _until {
    if (!_hasAppt) return Duration.zero;
    final d = _appointmentStart.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  String get _countdownLabel {
    if (!_hasAppt) return 'No upcoming visit';
    final d = _until;
    if (d == Duration.zero) return 'Your visit window is open';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) return '${h}h ${m}m ${s}s';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: const Color(0xFFF8FAFB),
      child: CustomScrollView(
        slivers: [
          if (_loading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${widget.userName} 👋',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w900,
                                fontSize: 22,
                                letterSpacing: -0.4,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _subtitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.muted,
                                fontSize: 13,
                                height: 1.35,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    elevation: 0,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(Icons.notifications_none_rounded, color: AppColors.navy.withValues(alpha: 0.75), size: 24),
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: AppColors.coral,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
            sliver: SliverToBoxAdapter(
              child: _hasAppt
                  ? _NextAppointmentCard(
                      countdown: _countdownLabel,
                      weekday: _weekdayLong(_appointmentStart),
                      day: '${_appointmentStart.day}',
                      monthLine: _monthYear(_appointmentStart),
                      timeLabel: _fmtTime12(_appointmentStart),
                      serial: _serialStr,
                      chamber: () {
                        final lines = <String>[
                          if (_chamberName.isNotEmpty) _chamberName,
                          if (_chamberAddress.isNotEmpty) _chamberAddress,
                        ];
                        final t = lines.join('\n');
                        return t.isEmpty ? 'Chamber TBA' : t;
                      }(),
                      onTap: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(builder: (_) => const AllAppointmentsScreen()),
                        );
                      },
                    )
                  : _SoftCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Next appointment',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No upcoming visit scheduled. Book from the tab below when you are ready.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.muted, height: 1.4),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            sliver: SliverToBoxAdapter(
              child: _SoftCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.lightbulb_outline_rounded, color: AppColors.teal.withValues(alpha: 0.9), size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily health tip',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                  letterSpacing: -0.2,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _tip,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.muted,
                                  height: 1.45,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
         
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Recent prescription',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      letterSpacing: -0.2,
                    ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            sliver: SliverToBoxAdapter(
              child: _SoftCard(
                onTap: _recentRxId == null
                    ? null
                    : () async {
                        try {
                          final data = await MedicareApi().prescriptionDetail(_recentRxId!);
                          final p = data['prescription'] as Map<String, dynamic>?;
                          if (!context.mounted || p == null) return;
                          final record = prescriptionFromApi(p);
                          await Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => PrescriptionDetailScreen(record: record),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(AuthRepository.instance.readableError(e))),
                          );
                        }
                      },
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.description_outlined, color: AppColors.teal, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _rxTitle,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _rxSubtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.muted,
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColors.muted.withValues(alpha: 0.45)),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Recent test results',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      letterSpacing: -0.2,
                    ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
            sliver: SliverToBoxAdapter(
              child: _SoftCard(
                onTap: () {},
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.lightTealSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.lightTeal),
                      ),
                      child: Icon(Icons.biotech_outlined, color: AppColors.teal, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _labName,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: AppColors.navy,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                ),
                              ),
                              if (_labStatus.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _labStatus,
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 10,
                                        ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _labDate.isEmpty ? 'No recent uploads' : 'Uploaded · $_labDate',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.muted,
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColors.muted.withValues(alpha: 0.45)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextAppointmentCard extends StatelessWidget {
  const _NextAppointmentCard({
    required this.countdown,
    required this.weekday,
    required this.day,
    required this.monthLine,
    required this.timeLabel,
    required this.serial,
    required this.chamber,
    required this.onTap,
  });

  final String countdown;
  final String weekday;
  final String day;
  final String monthLine;
  final String timeLabel;
  final String serial;
  final String chamber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 12),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Material(
        color: AppColors.teal,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.white24,
          highlightColor: Colors.white10,
          child: Stack(
            children: [
          Positioned(
            right: -20,
            top: -16,
            child: Icon(Icons.favorite_border_rounded, size: 120, color: Colors.white.withValues(alpha: 0.08)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Upcoming',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              letterSpacing: 0.04,
                            ),
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.schedule_rounded, color: Colors.white.withValues(alpha: 0.9), size: 20),
                    const SizedBox(width: 6),
                    Text(
                      countdown,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Next appointment',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  weekday,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      day,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 40,
                            height: 1,
                            letterSpacing: -1.2,
                          ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        monthLine,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              letterSpacing: -0.2,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _miniChip(Icons.access_time_rounded, timeLabel),
                    const SizedBox(width: 8),
                    _miniChip(Icons.format_list_numbered_rounded, 'Serial $serial'),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  chamber,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        fontSize: 13,
                      ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      'See all appointments',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            letterSpacing: 0.02,
                          ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, color: Colors.white.withValues(alpha: 0.95), size: 18),
                  ],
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

  static Widget _miniChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white.withValues(alpha: 0.95)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftCard extends StatelessWidget {
  const _SoftCard({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
            spreadRadius: -6,
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: card,
      ),
    );
  }
}
