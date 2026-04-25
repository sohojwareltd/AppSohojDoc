import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/auth_repository.dart';
import '../api/medicare_api.dart';
import '../app_colors.dart';
import 'booking_arrival_summary_screen.dart';
import 'booking_models.dart';
import 'booking_slot_logic.dart';

class SelectBookingDateScreen extends StatefulWidget {
  const SelectBookingDateScreen({super.key, required this.chamber});

  final Chamber chamber;

  @override
  State<SelectBookingDateScreen> createState() => _SelectBookingDateScreenState();
}

class _SelectBookingDateScreenState extends State<SelectBookingDateScreen> {
  late DateTime _visibleMonth;
  var _loadingMeta = true;
  String? _metaError;
  Set<int> _closedWeekdays = {};
  List<({DateTime start, DateTime end})> _ranges = [];

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _visibleMonth = DateTime(n.year, n.month);
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    setState(() {
      _loadingMeta = true;
      _metaError = null;
    });
    try {
      final api = MedicareApi();
      final r = await api.fetchUnavailableRanges(
        widget.chamber.id.isEmpty ? null : widget.chamber.id,
      );
      final ranges = <({DateTime start, DateTime end})>[];
      for (final m in r.ranges) {
        final s = DateTime.tryParse(m['start_date'] ?? '');
        final e = DateTime.tryParse(m['end_date'] ?? '');
        if (s != null && e != null) {
          ranges.add((
            start: DateTime(s.year, s.month, s.day),
            end: DateTime(e.year, e.month, e.day),
          ));
        }
      }
      if (!mounted) return;
      setState(() {
        _closedWeekdays = r.closedWeekdays.toSet();
        _ranges = ranges;
        _loadingMeta = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _metaError = AuthRepository.instance.readableError(e);
        _loadingMeta = false;
      });
    }
  }

  bool _isUnavailable(DateTime day) {
    if (_metaError != null) return true;
    return isDateUnavailableForBooking(
      day: day,
      closedWeekdaysApi: _closedWeekdays,
      unavailableRanges: _ranges,
    );
  }

  void _prevMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    });
  }

  Future<void> _onSelectDay(DateTime day) async {
    if (_isUnavailable(day)) return;
    try {
      final api = MedicareApi();
      final ymd = dateToYmd(day);
      final p = await api.fetchBookingPreview(
        dateYmd: ymd,
        chamberId: widget.chamber.id.isEmpty ? null : widget.chamber.id,
        timeHm: null,
      );
      final est = estimateFromApiPreview(day, p.serial, p.estimatedTimeHm);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => BookingArrivalSummaryScreen(
            chamber: widget.chamber,
            selectedDate: day,
            estimate: est,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    final firstWeekday = DateTime(_visibleMonth.year, _visibleMonth.month).weekday;
    final daysInMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final leading = firstWeekday - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.white,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.navy.withValues(alpha: 0.9)),
          ),
          title: Text(
            'Pick a date',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
          ),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            if (_loadingMeta)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_metaError != null) ...[
              Text(
                _metaError!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.coral, fontWeight: FontWeight.w600),
              ),
              TextButton(onPressed: _loadMeta, child: const Text('Retry')),
              const SizedBox(height: 12),
            ],
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.lightTealSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.lightTeal),
              ),
              child: Row(
                children: [
                  Icon(Icons.place_outlined, color: AppColors.teal.withValues(alpha: 0.9), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.chamber.name,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.chamber.address,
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
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                IconButton(onPressed: _prevMonth, icon: Icon(Icons.chevron_left_rounded, color: AppColors.navy.withValues(alpha: 0.85))),
                Expanded(
                  child: Text(
                    '${months[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        ),
                  ),
                ),
                IconButton(onPressed: _nextMonth, icon: Icon(Icons.chevron_right_rounded, color: AppColors.navy.withValues(alpha: 0.85))),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                  .map(
                    (e) => Expanded(
                      child: Center(
                        child: Text(
                          e,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                              ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: leading + daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 10,
                crossAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                if (index < leading) return const SizedBox.shrink();
                final dayNum = index - leading + 1;
                final day = DateTime(_visibleMonth.year, _visibleMonth.month, dayNum);
                final blocked = _isUnavailable(day);
                final isToday =
                    day.year == DateTime.now().year && day.month == DateTime.now().month && day.day == DateTime.now().day;
                return _DayCell(
                  label: '$dayNum',
                  blocked: blocked,
                  isToday: isToday,
                  onTap: () => _onSelectDay(day),
                );
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _LegendDot(color: AppColors.coral.withValues(alpha: 0.85), label: 'Not available'),
                const SizedBox(width: 18),
                _LegendDot(color: AppColors.teal, label: 'Available'),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Tap an available day to see your estimated serial and suggested arrival time.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.muted,
                    height: 1.45,
                    fontSize: 12.5,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.label,
    required this.blocked,
    required this.isToday,
    required this.onTap,
  });

  final String label;
  final bool blocked;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (blocked) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.coral.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.coral.withValues(alpha: 0.38)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.coral.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppColors.coral,
                    decorationThickness: 2,
                  ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _CrossPainter(color: AppColors.coral.withValues(alpha: 0.35)),
              ),
            ),
          ],
        ),
      );
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            color: isToday ? AppColors.teal.withValues(alpha: 0.1) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isToday ? AppColors.teal : AppColors.divider.withValues(alpha: 0.88),
              width: isToday ? 1.55 : 1.05,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CrossPainter extends CustomPainter {
  _CrossPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(size.width * 0.2, size.height * 0.2), Offset(size.width * 0.8, size.height * 0.8), p);
    canvas.drawLine(Offset(size.width * 0.8, size.height * 0.2), Offset(size.width * 0.2, size.height * 0.8), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.muted,
                fontWeight: FontWeight.w700,
                fontSize: 11.5,
              ),
        ),
      ],
    );
  }
}
