import 'package:flutter/material.dart';

import '../api/auth_repository.dart';
import '../api/medicare_api.dart';
import '../app_colors.dart';
import '../login_screen.dart';
import '../profile_edit_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  var _loading = true;
  String _name = '';
  String _email = '';
  String _phone = '';
  String? _dobYmd;
  int? _age;
  String? _gender;
  double? _weight;
  String? _address;
  var _emailVerified = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  static String _dash(String? v) {
    final t = v?.trim() ?? '';
    return t.isEmpty ? '—' : t;
  }

  static String _formatDob(String? ymd) {
    if (ymd == null || ymd.trim().isEmpty) return '—';
    final d = DateTime.tryParse(ymd.trim());
    if (d == null) return ymd.trim();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  static int? _calculateAgeFromDob(String? ymd) {
    if (ymd == null || ymd.trim().isEmpty) return null;
    final dob = DateTime.tryParse(ymd.trim());
    if (dob == null) return null;

    final today = DateTime.now();
    if (dob.isAfter(today)) return null;

    var years = today.year - dob.year;
    final hasHadBirthdayThisYear =
        today.month > dob.month || (today.month == dob.month && today.day >= dob.day);
    if (!hasHadBirthdayThisYear) years -= 1;

    return years >= 0 ? years : null;
  }

  static String _formatGender(String? raw) {
    final g = raw?.trim().toLowerCase() ?? '';
    if (g.isEmpty) return '—';
    return switch (g) {
      'male' => 'Male',
      'female' => 'Female',
      'other' => 'Other',
      _ => raw!.trim(),
    };
  }

  static String _formatWeight(double? w) {
    if (w == null) return '—';
    final t = w == w.roundToDouble() ? w.round().toString() : w.toStringAsFixed(1);
    return '$t kg';
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final data = await MedicareApi().patientProfile();
      final user = data['user'] as Map<String, dynamic>?;
      final profile = data['profile'] as Map<String, dynamic>? ?? {};
      if (!mounted || user == null) return;
      final ev = user['email_verified_at'];
      final verified = ev != null && ev.toString().trim().isNotEmpty;
      setState(() {
        _name = user['name'] as String? ?? '';
        _email = user['email'] as String? ?? user['username'] as String? ?? '';
        _phone = user['phone'] as String? ?? '';
        _dobYmd = profile['date_of_birth'] as String?;
        final profileAge = (profile['age'] as num?)?.toInt();
        _age = profileAge ?? _calculateAgeFromDob(_dobYmd);
        _gender = profile['gender'] as String?;
        final w = profile['weight'];
        if (w is num) {
          _weight = w.toDouble();
        } else if (w != null) {
          _weight = double.tryParse(w.toString());
        } else {
          _weight = null;
        }
        _address = profile['address'] as String?;
        _emailVerified = verified;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
    }
  }

  List<_InfoRow> _personalRows() {
    return [
      _InfoRow(icon: Icons.phone_iphone_rounded, label: 'Mobile', value: _dash(_phone)),
      _InfoRow(icon: Icons.cake_outlined, label: 'Date of birth', value: _formatDob(_dobYmd)),
      _InfoRow(
        icon: Icons.cake_rounded,
        label: 'Age',
        value: _age == null ? '—' : '$_age yrs',
      ),
      _InfoRow(icon: Icons.wc_outlined, label: 'Gender', value: _formatGender(_gender)),
      _InfoRow(icon: Icons.monitor_weight_outlined, label: 'Weight', value: _formatWeight(_weight)),
      _InfoRow(icon: Icons.home_outlined, label: 'Address', value: _dash(_address)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: const Color(0xFFF8FAFB),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, top + 16, 20, 8),
              child: Text(
                'Profile',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      letterSpacing: -0.4,
                    ),
              ),
            ),
          ),
          if (_loading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator(color: AppColors.teal)),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                      spreadRadius: -4,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppColors.teal,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.teal.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.person_rounded, color: Colors.white, size: 36),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _name.isEmpty ? 'Patient' : _name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                  letterSpacing: -0.3,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _email.isEmpty ? '—' : _email,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.muted,
                                  fontSize: 13,
                                ),
                          ),
                          if (_emailVerified) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.verified_rounded, size: 16, color: AppColors.teal.withValues(alpha: 0.9)),
                                const SizedBox(width: 4),
                                Text(
                                  'Email verified',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: AppColors.teal,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11.5,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(builder: (_) => const ProfileEditScreen()),
                        );
                        if (mounted) _loadProfile();
                      },
                      child: const Text('Edit', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Personal',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      letterSpacing: 0.06,
                    ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: _InfoCard(rows: _personalRows()),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Center(
                child: Text(
                  'SohojDoctor · v1.0.0',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.muted.withValues(alpha: 0.75),
                        fontWeight: FontWeight.w600,
                        fontSize: 11.5,
                      ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            sliver: SliverToBoxAdapter(
              child: OutlinedButton(
                onPressed: () async {
                  await AuthRepository.instance.logout();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil<void>(
                    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.coral,
                  side: BorderSide(color: AppColors.coral.withValues(alpha: 0.55)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Log out', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: AppColors.divider.withValues(alpha: 0.75)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(rows[i].icon, color: AppColors.teal, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rows[i].label,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                letterSpacing: 0.03,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          rows[i].value,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                height: 1.35,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
