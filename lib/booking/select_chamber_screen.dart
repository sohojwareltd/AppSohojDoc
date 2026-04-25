import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/auth_repository.dart';
import '../api/medicare_api.dart';
import '../app_colors.dart';
import 'booking_models.dart';
import 'select_booking_date_screen.dart';

class SelectChamberScreen extends StatefulWidget {
  const SelectChamberScreen({super.key});

  @override
  State<SelectChamberScreen> createState() => _SelectChamberScreenState();
}

class _SelectChamberScreenState extends State<SelectChamberScreen> {
  var _loading = true;
  String? _error;
  List<Chamber> _chambers = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await MedicareApi().fetchChambers();
      if (!mounted) return;
      setState(() {
        _chambers = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AuthRepository.instance.readableError(e);
        _loading = false;
      });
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
            'Book appointment',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
          ),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(
              'Choose a chamber',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w900,
                    fontSize: 26,
                    letterSpacing: -0.6,
                    height: 1.1,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select where you would like to be seen. You can pick a date next.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.muted,
                    height: 1.45,
                    fontSize: 14,
                  ),
            ),
            const SizedBox(height: 22),
            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
            else if (_error != null) ...[
              Text(_error!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.coral)),
              TextButton(onPressed: _load, child: const Text('Retry')),
            ] else if (_chambers.isEmpty)
              Text(
                'No chambers are available right now.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
              )
            else
              for (final c in _chambers) ...[
                _ChamberCard(
                  chamber: c,
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(builder: (_) => SelectBookingDateScreen(chamber: c)),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _ChamberCard extends StatelessWidget {
  const _ChamberCard({required this.chamber, required this.onTap});

  final Chamber chamber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFB),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.9)),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.lightTeal),
                ),
                child: Icon(Icons.local_hospital_outlined, color: AppColors.teal, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chamber.name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            height: 1.25,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      chamber.address,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.muted,
                            height: 1.4,
                            fontSize: 13,
                          ),
                    ),
                    if (chamber.distanceLabel != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        chamber.distanceLabel!,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.teal,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.muted.withValues(alpha: 0.5)),
            ],
          ),
        ),
      ),
    );
  }
}
