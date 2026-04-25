import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/auth_repository.dart';
import '../api/medicare_api.dart';
import '../app_colors.dart';
import '../auth_widgets.dart';
import 'booking_models.dart';
import 'booking_slot_logic.dart';
import 'booking_success_screen.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({
    super.key,
    required this.chamber,
    required this.selectedDate,
    required this.estimate,
  });

  final Chamber chamber;
  final DateTime selectedDate;
  final BookingSlotEstimate estimate;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  static const _reasons = [
    'Follow-up visit',
    'New symptoms',
    'Prescription refill',
    'Lab review',
    'Other',
  ];

  String? _reason;
  final _notes = TextEditingController();
  final _phone = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  var _submitting = false;

  @override
  void initState() {
    super.initState();
    _prefillProfile();
  }

  Future<void> _prefillProfile() async {
    try {
      final data = await MedicareApi().patientProfile();
      final user = data['user'] as Map<String, dynamic>?;
      final profile = data['profile'] as Map<String, dynamic>?;
      if (!mounted) return;
      if (user != null) {
        _name.text = user['name'] as String? ?? '';
        _phone.text = user['phone'] as String? ?? '';
        _email.text = user['email'] as String? ?? '';
      }
      if (profile != null && _phone.text.isEmpty) {
        _phone.text = profile['phone']?.toString() ?? '';
      }
      setState(() {});
    } catch (_) {
      // guest booking — leave fields empty
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    _phone.dispose();
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _reason != null && _phone.text.trim().length >= 8 && _name.text.trim().isNotEmpty && !_submitting;

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() => _submitting = true);
    try {
      final symptoms = [_reason!, if (_notes.text.trim().isNotEmpty) _notes.text.trim()].join('\n');
      final res = await MedicareApi().bookAppointment(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim().isEmpty ? null : _email.text.trim(),
        dateYmd: dateToYmd(widget.selectedDate),
        timeHm: null,
        symptoms: symptoms,
        chamberId: widget.chamber.id.isEmpty ? null : widget.chamber.id,
      );
      if (!mounted) return;
      final serial = (res['serial_no'] as num?)?.toInt() ?? widget.estimate.estimatedSerial;
      final et = res['estimated_time']?.toString();
      final arriveLabel = et != null && et.isNotEmpty
          ? formatTime12(estimateFromApiPreview(widget.selectedDate, serial, et).arriveByTime)
          : formatTime12(widget.estimate.arriveByTime);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => BookingSuccessScreen(
            chamberName: widget.chamber.name,
            visitDateLabel: formatFullDate(widget.estimate.date),
            serial: serial,
            arriveLabel: arriveLabel,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
    }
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
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.navy.withValues(alpha: 0.9)),
          ),
          title: Text(
            'Visit details',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
          ),
          centerTitle: true,
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + MediaQuery.paddingOf(context).bottom),
          children: [
            Text(
              'Almost done',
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
              'Share a few details so the chamber can prepare for your visit.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.muted,
                    height: 1.45,
                    fontSize: 14,
                  ),
            ),
            const SizedBox(height: 22),
            AuthTextField(
              dense: true,
              label: 'Full name',
              controller: _name,
              hint: 'Name for this booking',
              icon: Icons.person_outline_rounded,
              prefixIconColor: AppColors.muted.withValues(alpha: 0.88),
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: 10),
            AuthTextField(
              dense: true,
              label: 'Email (optional)',
              controller: _email,
              hint: 'For confirmation',
              icon: Icons.mail_outline_rounded,
              prefixIconColor: AppColors.muted.withValues(alpha: 0.88),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 18),
            Text(
              'Reason for visit',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    letterSpacing: -0.15,
                  ),
            ),
            const SizedBox(height: 10),
            ..._reasons.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: const Color(0xFFF8FAFB),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => setState(() => _reason = r),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _reason == r ? AppColors.teal : AppColors.divider.withValues(alpha: 0.85),
                          width: _reason == r ? 1.6 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _reason == r ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                            color: _reason == r ? AppColors.teal : AppColors.muted.withValues(alpha: 0.55),
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              r,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Additional notes (optional)',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    letterSpacing: -0.15,
                  ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notes,
              maxLines: 4,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
              decoration: InputDecoration(
                hintText: 'Anything else we should know?',
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.muted.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.fieldBorder, width: 1.2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.teal, width: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AuthTextField(
              dense: true,
              label: 'Mobile number',
              controller: _phone,
              hint: 'Contact number for this visit',
              icon: Icons.phone_iphone_rounded,
              prefixIconColor: AppColors.muted.withValues(alpha: 0.88),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              label: _submitting ? 'Submitting…' : 'Submit booking',
              onPressed: _canSubmit ? _submit : null,
              height: 54,
              fontSize: 15.5,
              cornerRadius: 15,
              iconSize: 19,
            ),
          ],
        ),
      ),
    );
  }
}
