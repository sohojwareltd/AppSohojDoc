import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

enum NotificationKind { appointment, lab, prescription, reminder, system }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.kind,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final NotificationKind kind;
  final bool read;
}

/// In-app notification center (example data for demo).
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<AppNotification> _items;

  @override
  void initState() {
    super.initState();
    _items = [
      const AppNotification(
        id: '1',
        title: 'Appointment confirmed',
        body: 'Thu, 24 Apr · 10:30 AM at MediCare Chamber — Dhanmondi. Est. serial #12.',
        timeLabel: '2h ago',
        kind: NotificationKind.appointment,
        read: false,
      ),
      const AppNotification(
        id: '2',
        title: 'Lab report received',
        body: 'Your uploaded CBC & CRP is now saved under Lab reports.',
        timeLabel: 'Yesterday',
        kind: NotificationKind.lab,
        read: false,
      ),
      const AppNotification(
        id: '3',
        title: 'Prescription refill reminder',
        body: 'Paracetamol 500 mg has 2 refills left. Tap Prescriptions to request a renewal.',
        timeLabel: 'Yesterday',
        kind: NotificationKind.prescription,
        read: true,
      ),
      const AppNotification(
        id: '4',
        title: 'Gentle reminder',
        body: 'Stay hydrated today — aim for a glass of water every couple of hours.',
        timeLabel: '3 days ago',
        kind: NotificationKind.reminder,
        read: true,
      ),
      const AppNotification(
        id: '5',
        title: 'Profile updated',
        body: 'Your contact number was saved successfully.',
        timeLabel: '1 week ago',
        kind: NotificationKind.system,
        read: true,
      ),
    ];
  }

  int get _unread => _items.where((e) => !e.read).length;

  void _markAllRead() {
    setState(() {
      _items = [
        for (final n in _items)
          AppNotification(
            id: n.id,
            title: n.title,
            body: n.body,
            timeLabel: n.timeLabel,
            kind: n.kind,
            read: true,
          ),
      ];
    });
  }

  void _toggleRead(int index) {
    setState(() {
      final n = _items[index];
      _items[index] = AppNotification(
        id: n.id,
        title: n.title,
        body: n.body,
        timeLabel: n.timeLabel,
        kind: n.kind,
        read: !n.read,
      );
    });
  }

  IconData _iconFor(NotificationKind k) {
    return switch (k) {
      NotificationKind.appointment => Icons.event_available_rounded,
      NotificationKind.lab => Icons.science_outlined,
      NotificationKind.prescription => Icons.medication_outlined,
      NotificationKind.reminder => Icons.spa_outlined,
      NotificationKind.system => Icons.info_outline_rounded,
    };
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
            'Notifications',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
          ),
          centerTitle: true,
          actions: [
            if (_unread > 0)
              TextButton(
                onPressed: _markAllRead,
                child: Text(
                  'Mark all read',
                  style: TextStyle(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                child: Text(
                  _unread > 0 ? '$_unread unread' : 'You are all caught up',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        letterSpacing: 0.02,
                      ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final n = _items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _NotificationTile(
                        icon: _iconFor(n.kind),
                        title: n.title,
                        body: n.body,
                        timeLabel: n.timeLabel,
                        unread: !n.read,
                        onTap: () => _toggleRead(index),
                      ),
                    );
                  },
                  childCount: _items.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.unread,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final String timeLabel;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
            boxShadow: [
              if (unread)
                BoxShadow(
                  color: AppColors.teal.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: unread ? AppColors.teal.withValues(alpha: 0.1) : AppColors.lightTealSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: unread ? AppColors.teal.withValues(alpha: 0.25) : AppColors.lightTeal),
                ),
                child: Icon(icon, color: AppColors.teal, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  height: 1.25,
                                ),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 6, top: 4),
                            decoration: const BoxDecoration(
                              color: AppColors.teal,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      body,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.muted,
                            height: 1.45,
                            fontSize: 13.5,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      timeLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.muted.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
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
}
