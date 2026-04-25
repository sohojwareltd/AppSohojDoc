import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../auth_widgets.dart';
import 'booking_form_screen.dart';
import 'booking_models.dart';
import 'booking_slot_logic.dart';

class BookingArrivalSummaryScreen extends StatelessWidget {
  const BookingArrivalSummaryScreen({
    super.key,
    required this.chamber,
    required this.selectedDate,
    required this.estimate,
  });

  final Chamber chamber;
  final DateTime selectedDate;
  final BookingSlotEstimate estimate;

  @override
  Widget build(BuildContext context) {
    final dateLine = formatFullDate(estimate.date);
    final arrive = formatTime12(estimate.arriveByTime);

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
            'Your visit window',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Estimated queue & arrival',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'These values are indicative and may shift slightly on the day of your visit.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.muted,
                      height: 1.45,
                      fontSize: 14,
                    ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  children: [
                    _InfoTile(icon: Icons.local_hospital_outlined, title: 'Chamber', value: chamber.name),
                    const SizedBox(height: 10),
                    _InfoTile(icon: Icons.event_rounded, title: 'Date', value: dateLine),
                    const SizedBox(height: 10),
                    _InfoTile(icon: Icons.format_list_numbered_rounded, title: 'Est. serial', value: '#${estimate.estimatedSerial}'),
                    const SizedBox(height: 10),
                    _InfoTile(icon: Icons.schedule_rounded, title: 'Arrive by', value: arrive),
                    const SizedBox(height: 10),
                    _InfoTile(icon: Icons.wb_sunny_outlined, title: 'Session', value: estimate.slotLabel),
                  ],
                ),
              ),
              AuthPrimaryButton(
                label: 'Confirm & continue',
                onPressed: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => BookingFormScreen(
                        chamber: chamber,
                        selectedDate: selectedDate,
                        estimate: estimate,
                      ),
                    ),
                  );
                },
                height: 54,
                fontSize: 15.5,
                cornerRadius: 15,
                iconSize: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.85)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.lightTeal),
            ),
            child: Icon(icon, color: AppColors.teal, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        letterSpacing: 0.04,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        height: 1.3,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
