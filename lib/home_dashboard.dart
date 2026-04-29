import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/auth_repository.dart';
import 'api/medicare_api.dart';
import 'api/prescription_mapper.dart';
import 'app_colors.dart';
import 'appointments/all_appointments_screen.dart';
import 'notifications_screen.dart';
import 'responsive_layout.dart';
import 'tabs/lab_reports_screen.dart';
import 'tabs/prescription_detail_screen.dart';

/// Main home tab: greeting, next visit countdown, tips, location, recent Rx & labs.
class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key, this.userName = 'Fatima', this.refreshKey = 0});

  final String userName;
  final int refreshKey;

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  var _loading = true;
  String _tip =
      'A short walk after meals can help steady your energy through the afternoon.';
  String _tipCategory = 'Wellness';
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
  Timer? _tipRotationTimer;
  List<Map<String, String>> _tips = const [];
  int _currentTipIndex = 0;

  static const _tipRotationInterval = Duration(seconds: 8);

  static int? _toIntId(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static const _healthTipsAssetPath = 'lib/health_tips.json';

  static bool _isPendingStatus(String? status) =>
      (status ?? '').trim().toLowerCase() == 'pending';

  static bool _looksLikeFileName(String value) {
    final v = value.trim().toLowerCase();
    if (v.isEmpty) return false;
    return v.contains('.') ||
        v.contains('image_picker') ||
        v.contains('screenshot') ||
        v.contains('whatsapp') ||
        v.contains('img_') ||
        v.contains('dsc_');
  }

  static String _friendlyUploadTitle(String? rawName) {
    final name = (rawName ?? '').trim();
    if (name.isEmpty) return 'Uploaded report';
    if (_looksLikeFileName(name)) return 'Uploaded report';
    return name;
  }

  static DateTime? _dateTimeFromDateAndTime(String? date, String? time) {
    if (date == null || date.isEmpty) return null;
    final t = (time == null || time.isEmpty)
        ? '00:00:00'
        : (time.length == 5 ? '$time:00' : time);
    return DateTime.tryParse('${date}T$t');
  }

  Map<String, dynamic>? _pickLatestPendingAppointment(
    List<dynamic> upcomingRaw,
  ) {
    final pending = upcomingRaw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((e) => _isPendingStatus(e['status']?.toString()))
        .toList();
    if (pending.isEmpty) return null;
    pending.sort((a, b) {
      final ad = _dateTimeFromDateAndTime(
        a['date'] as String?,
        a['time']?.toString(),
      );
      final bd = _dateTimeFromDateAndTime(
        b['date'] as String?,
        b['time']?.toString(),
      );
      if (ad == null && bd == null) return 0;
      if (ad == null) return 1;
      if (bd == null) return -1;
      return bd.compareTo(ad); // latest first
    });
    return pending.first;
  }

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _loadDashboard();
  }

  @override
  void didUpdateWidget(covariant HomeDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshKey != widget.refreshKey) {
      _loadDashboard();
    }
  }

  void _applyTipAt(int index) {
    if (_tips.isEmpty) return;
    final normalized = index % _tips.length;
    final selected = _tips[normalized];
    final text = selected['tip']?.trim() ?? '';
    if (text.isEmpty) return;
    _currentTipIndex = normalized;
    _tip = text;
    final category = selected['category']?.trim() ?? '';
    if (category.isNotEmpty) _tipCategory = category;
  }

  void _startTipRotation() {
    _tipRotationTimer?.cancel();
    if (_tips.length < 2) return;
    _tipRotationTimer = Timer.periodic(_tipRotationInterval, (_) {
      if (!mounted || _tips.isEmpty) return;
      setState(() {
        _applyTipAt(_currentTipIndex + 1);
      });
    });
  }

  Future<void> _loadDashboard() async {
    setState(() => _loading = true);
    try {
      final api = MedicareApi();
      final responses = await Future.wait<Map<String, dynamic>>([
        api.dashboardMobile(),
        api.appointmentsMobile(),
      ]);
      final raw = responses[0];
      final appointmentsRaw = responses[1];
      final dash = raw['dashboard'] as Map<String, dynamic>?;
      if (dash != null) {
        final g = dash['greeting'] as Map<String, dynamic>?;
        if (g != null) {
          _subtitle = g['subtitle'] as String? ?? _subtitle;
        }
        final tip = dash['daily_tip'] as Map<String, dynamic>?;
        if (tip != null) {
          _tip = tip['text'] as String? ?? _tip;
          _tipCategory = tip['category'] as String? ?? _tipCategory;
        }
        final yc = dash['your_chamber'] as Map<String, dynamic>?;
        if (yc != null) {
          _chamberName = yc['name'] as String? ?? '';
          _chamberAddress = yc['location'] as String? ?? '';
        }
        final mobileAppointments = appointmentsRaw['appointments']
            as Map<String, dynamic>?;
        final upcomingList = mobileAppointments?['upcoming'] as List<dynamic>? ?? [];
        final latestPending = _pickLatestPendingAppointment(upcomingList);

        if (latestPending != null) {
          final at = _dateTimeFromDateAndTime(
            latestPending['date'] as String?,
            latestPending['time']?.toString(),
          );
          if (at != null) {
            _hasAppt = true;
            _appointmentStart = at;
            _serialStr = latestPending['serial_no']?.toString() ?? '—';
            final chamber = latestPending['chamber'] as Map<String, dynamic>?;
            _chamberName = chamber?['name'] as String? ?? _chamberName;
            _chamberAddress =
                chamber?['location'] as String? ?? _chamberAddress;
          } else {
            _hasAppt = false;
          }
        } else {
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
        }
        final rx = dash['recent_prescription'] as Map<String, dynamic>?;
        if (rx != null) {
          _recentRxId = _toIntId(rx['id']);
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
          _labName = _friendlyUploadTitle(lab['name'] as String?);
          _labDate = lab['uploaded_at'] as String? ?? '';
          _labStatus = lab['status'] as String? ?? '';
        }
      }
      await _loadTipFromLocalJson();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AuthRepository.instance.readableError(e))),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _loadTipFromLocalJson() async {
    try {
      final raw = await rootBundle.loadString(_healthTipsAssetPath);
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final tips = decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .map(
            (e) => <String, String>{
              'tip': e['tip']?.toString() ?? '',
              'category': e['category']?.toString() ?? '',
            },
          )
          .where((e) => e['tip']!.trim().isNotEmpty)
          .toList();
      if (tips.isEmpty) return;

      final dayIndex = DateTime.now().difference(DateTime(2020)).inDays;
      _tips = tips;
      _applyTipAt(dayIndex);
      _startTipRotation();
    } catch (_) {
      // Keep the API/default tip when local asset parsing fails.
    }
  }

  static String _weekdayLong(DateTime d) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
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
    const months = [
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
    return '${months[d.month - 1]} ${d.year}';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _tipRotationTimer?.cancel();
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
    final horizontal = ResponsiveLayout.horizontalPadding(context);
    final maxWidth = ResponsiveLayout.maxContentWidth(context);
    return ColoredBox(
      color: const Color(0xFFF8FAFB),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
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
                  padding: EdgeInsets.fromLTRB(
                    horizontal,
                    top + 8,
                    horizontal,
                    8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${widget.userName} ',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 22,
                                    letterSpacing: -0.4,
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
                              MaterialPageRoute<void>(
                                builder: (_) => const NotificationsScreen(),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Icon(
                                  Icons.notifications_none_rounded,
                                  color: AppColors.navy.withValues(alpha: 0.75),
                                  size: 24,
                                ),
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: AppColors.coral,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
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
                padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 10),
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
                              MaterialPageRoute<void>(
                                builder: (_) => const AllAppointmentsScreen(),
                              ),
                            );
                          },
                        )
                      : _SoftCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Next appointment',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: AppColors.navy,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No upcoming visit scheduled. Book from the tab below when you are ready.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.muted,
                                      height: 1.4,
                                    ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 10),
                sliver: SliverToBoxAdapter(
                  child: _DailyTipCard(
                    tip: _tip,
                    category: _tipCategory,
                  ),
                ),
              ),

              SliverPadding(
                padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 10),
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
                padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 10),
                sliver: SliverToBoxAdapter(
                  child: _SoftCard(
                    onTap: _recentRxId == null
                        ? null
                        : () async {
                            try {
                              final data = await MedicareApi()
                                  .prescriptionDetail(_recentRxId!);
                              final p =
                                  data['prescription'] as Map<String, dynamic>?;
                              if (!context.mounted || p == null) return;
                              final record = prescriptionFromApi(p);
                              await Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      PrescriptionDetailScreen(record: record),
                                ),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    AuthRepository.instance.readableError(e),
                                  ),
                                ),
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
                          child: Icon(
                            Icons.description_outlined,
                            color: AppColors.teal,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _rxTitle,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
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
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.muted,
                                      fontSize: 12.5,
                                      height: 1.35,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.muted.withValues(alpha: 0.45),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(horizontal, 6, horizontal, 10),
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
                padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 110),
                sliver: SliverToBoxAdapter(
                  child: _SoftCard(
                    onTap: () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const LabReportsScreen(),
                        ),
                      );
                    },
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
                          child: Icon(
                            Icons.biotech_outlined,
                            color: AppColors.teal,
                            size: 22,
                          ),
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
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: AppColors.navy,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                    ),
                                  ),
                                  if (_labStatus.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _labStatus,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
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
                                _labDate.isEmpty
                                    ? 'No recent uploads'
                                    : 'Uploaded · $_labDate',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.muted,
                                      fontSize: 12.5,
                                      height: 1.35,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.muted.withValues(alpha: 0.45),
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
                child: Icon(
                  Icons.favorite_border_rounded,
                  size: 120,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Upcoming',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                  letterSpacing: 0.04,
                                ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.schedule_rounded,
                          color: Colors.white.withValues(alpha: 0.9),
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          countdown,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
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
                          style: Theme.of(context).textTheme.displaySmall
                              ?.copyWith(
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
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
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
                        _miniChip(
                          Icons.format_list_numbered_rounded,
                          'Serial $serial',
                        ),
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
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                letterSpacing: 0.02,
                              ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white.withValues(alpha: 0.95),
                          size: 18,
                        ),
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

class _DailyTipCard extends StatelessWidget {
  const _DailyTipCard({required this.tip, required this.category});

  final String tip;
  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.teal.withValues(alpha: 0.14),
            Colors.white,
          ],
        ),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.teal.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(
                  Icons.tips_and_updates_outlined,
                  color: AppColors.teal,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Daily health tip',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  category,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w800,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '“$tip”',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.navy.withValues(alpha: 0.82),
              height: 1.5,
              fontSize: 13.8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
