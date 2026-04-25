import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../auth_widgets.dart';

class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({
    super.key,
    required this.chamberName,
    required this.visitDateLabel,
    required this.serial,
    required this.arriveLabel,
  });

  final String chamberName;
  final String visitDateLabel;
  final int serial;
  final String arriveLabel;

  void _done(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.white,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
                  ),
                  child: const Icon(Icons.check_rounded, color: AppColors.success, size: 48),
                ),
                const SizedBox(height: 22),
                Text(
                  'Appointment booked',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w900,
                        fontSize: 26,
                        letterSpacing: -0.5,
                        height: 1.1,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'We have shared your visit details with the chamber. You will receive a confirmation shortly.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                        height: 1.45,
                        fontSize: 14,
                      ),
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider.withValues(alpha: 0.85)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(context, 'Chamber', chamberName),
                      const SizedBox(height: 10),
                      _line(context, 'Date', visitDateLabel),
                      const SizedBox(height: 10),
                      _line(context, 'Est. serial', '#$serial'),
                      const SizedBox(height: 10),
                      _line(context, 'Arrive by', arriveLabel),
                    ],
                  ),
                ),
                const Spacer(),
                AuthPrimaryButton(
                  label: 'Back to home',
                  onPressed: () => _done(context),
                  height: 54,
                  fontSize: 15.5,
                  cornerRadius: 15,
                  iconSize: 19,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _line(BuildContext context, String k, String v) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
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
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  height: 1.3,
                ),
          ),
        ),
      ],
    );
  }
}
