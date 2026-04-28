import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/auth_repository.dart';
import 'api/medicare_api.dart';
import 'app_colors.dart';

/// Patient profile editor — fields match `/api/patient/profile` (PUT).
class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _dobDisplay = TextEditingController();

  DateTime? _dob;
  String? _gender;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  static String _formatDobDisplay(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  static String _ymd(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _load() async {
    try {
      final data = await MedicareApi().patientProfile();
      final user = data['user'] as Map<String, dynamic>?;
      final profile = data['profile'] as Map<String, dynamic>? ?? {};
      if (!mounted || user == null) return;
      setState(() {
        _name.text = user['name'] as String? ?? '';
        _email.text = user['email'] as String? ?? user['username'] as String? ?? '';
        _phone.text = user['phone'] as String? ?? '';
        _address.text = profile['address'] as String? ?? '';
        final age = profile['age'];
        if (age != null) {
          _age.text = age.toString();
        }
        final w = profile['weight'];
        if (w != null) {
          _weight.text = w is num ? w.toString() : w.toString();
        }
        _gender = profile['gender'] as String?;
        final dobStr = profile['date_of_birth'] as String?;
        if (dobStr != null && dobStr.isNotEmpty) {
          _dob = DateTime.tryParse(dobStr);
          _dobDisplay.text = _dob != null ? _formatDobDisplay(_dob!) : dobStr;
        } else {
          _dob = null;
          _dobDisplay.clear();
        }
      });
    } catch (_) {}
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = _dob ?? DateTime(now.year - 25, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 1),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dob = picked;
      _dobDisplay.text = _formatDobDisplay(picked);
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final body = <String, dynamic>{
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'address': _address.text.trim(),
      };
      if (_dob != null) {
        body['date_of_birth'] = _ymd(_dob!);
      }
      final age = int.tryParse(_age.text.trim());
      if (age != null) {
        body['age'] = age;
      }
      if (_gender != null && _gender!.trim().isNotEmpty) {
        body['gender'] = _gender!.trim();
      }
      final w = double.tryParse(_weight.text.trim());
      if (w != null) {
        body['weight'] = w;
      }

      await MedicareApi().updatePatientProfile(body);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved'), behavior: SnackBarBehavior.floating),
      );
      Navigator.of(context).maybePop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _age.dispose();
    _weight.dispose();
    _dobDisplay.dispose();
    super.dispose();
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
            icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.navy.withValues(alpha: 0.9)),
          ),
          title: Text(
            'Edit profile',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
          ),
          centerTitle: true,
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: Text(
                'Save',
                style: TextStyle(
                  color: _saving ? AppColors.muted : AppColors.teal,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + MediaQuery.paddingOf(context).bottom),
          children: [
            _FieldLabel('Full name'),
            _Field(controller: _name, hint: 'Your name', icon: Icons.person_outline_rounded),
            const SizedBox(height: 14),
            _FieldLabel('Email'),
            _Field(
              controller: _email,
              hint: 'Email',
              icon: Icons.mail_outline_rounded,
              keyboard: TextInputType.emailAddress,
              readOnly: true,
            ),
            const SizedBox(height: 14),
            _FieldLabel('Mobile'),
            _Field(controller: _phone, hint: 'Phone', icon: Icons.phone_iphone_rounded, keyboard: TextInputType.phone),
            const SizedBox(height: 14),
            _FieldLabel('Date of birth'),
            TextField(
              controller: _dobDisplay,
              readOnly: true,
              onTap: _pickDob,
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy, fontSize: 14),
              decoration: _inputDecoration(Icons.cake_outlined).copyWith(
                hintText: 'Tap to choose',
                hintStyle: TextStyle(color: AppColors.muted.withValues(alpha: 0.65), fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 14),
            _FieldLabel('Age (years)'),
            _Field(controller: _age, hint: 'Optional if DOB is set', icon: Icons.numbers_rounded, keyboard: TextInputType.number),
            const SizedBox(height: 14),
            _FieldLabel('Gender'),
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: _inputDecoration(Icons.wc_outlined),
              hint: const Text('Select', style: TextStyle(fontWeight: FontWeight.w600)),
              items: const [
                DropdownMenuItem(value: 'male', child: Text('Male', style: TextStyle(fontWeight: FontWeight.w700))),
                DropdownMenuItem(value: 'female', child: Text('Female', style: TextStyle(fontWeight: FontWeight.w700))),
                DropdownMenuItem(value: 'other', child: Text('Other', style: TextStyle(fontWeight: FontWeight.w700))),
              ],
              onChanged: (v) => setState(() => _gender = v),
            ),
            const SizedBox(height: 14),
            _FieldLabel('Weight (kg)'),
            _Field(controller: _weight, hint: 'e.g. 70', icon: Icons.monitor_weight_outlined, keyboard: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 14),
            _FieldLabel('Address'),
            TextField(
              controller: _address,
              maxLines: 3,
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy, fontSize: 14),
              decoration: _inputDecoration(Icons.home_outlined).copyWith(
                hintText: 'Street, area, city',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                    )
                  : const Text('Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
              letterSpacing: -0.1,
            ),
      ),
    );
  }
}

InputDecoration _inputDecoration(IconData icon) {
  return InputDecoration(
    prefixIcon: Icon(icon, color: AppColors.muted.withValues(alpha: 0.85), size: 22),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: AppColors.fieldBorder, width: 1.15),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.teal, width: 1.35),
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: AppColors.fieldBorder, width: 1.15),
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboard,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboard;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      readOnly: readOnly,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: AppColors.navy,
        fontSize: 14,
        letterSpacing: readOnly ? 0 : null,
      ),
      decoration: _inputDecoration(icon).copyWith(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.muted.withValues(alpha: 0.65), fontWeight: FontWeight.w500),
        filled: true,
        fillColor: readOnly ? const Color(0xFFF3F5F7) : Colors.white,
      ),
    );
  }
}
