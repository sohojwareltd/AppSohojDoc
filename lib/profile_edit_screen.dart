import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/auth_repository.dart';
import 'api/medicare_api.dart';
import 'app_colors.dart';

/// Example profile editor — wire fields to your user API.
class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _dob = TextEditingController();
  final _address = TextEditingController();
  String _blood = 'B+';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await MedicareApi().patientProfile();
      final user = data['user'] as Map<String, dynamic>?;
      final profile = data['profile'] as Map<String, dynamic>?;
      if (!mounted || user == null) return;
      setState(() {
        _name.text = user['name'] as String? ?? '';
        _email.text = user['email'] as String? ?? '';
        _phone.text = user['phone'] as String? ?? '';
        _address.text = profile?['address'] as String? ?? '';
        final dob = profile?['date_of_birth'] as String?;
        if (dob != null && dob.isNotEmpty) {
          _dob.text = dob;
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _dob.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    try {
      await MedicareApi().updatePatientProfile({
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'address': _address.text.trim(),
      });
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
              onPressed: _save,
              child: Text(
                'Save',
                style: TextStyle(
                  color: AppColors.teal,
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
            _Field(controller: _email, hint: 'Email', icon: Icons.mail_outline_rounded, keyboard: TextInputType.emailAddress),
            const SizedBox(height: 14),
            _FieldLabel('Mobile'),
            _Field(controller: _phone, hint: 'Phone', icon: Icons.phone_iphone_rounded, keyboard: TextInputType.phone),
            const SizedBox(height: 14),
            _FieldLabel('Date of birth'),
            _Field(controller: _dob, hint: 'DD MMM YYYY', icon: Icons.cake_outlined),
            const SizedBox(height: 14),
            _FieldLabel('Blood group'),
            DropdownButtonFormField<String>(
              key: ValueKey<String>(_blood),
              initialValue: _blood,
              decoration: _inputDecoration(Icons.bloodtype_outlined),
              items: ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-']
                  .map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontWeight: FontWeight.w700))))
                  .toList(),
              onChanged: (v) => setState(() => _blood = v ?? _blood),
            ),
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
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
              child: const Text('Save changes'),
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
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy, fontSize: 14),
      decoration: _inputDecoration(icon).copyWith(hintText: hint, hintStyle: TextStyle(color: AppColors.muted.withValues(alpha: 0.65), fontWeight: FontWeight.w500)),
    );
  }
}
