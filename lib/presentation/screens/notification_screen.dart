import 'package:flutter/material.dart';
import '../../services/local_notification_service.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  static const _items = [
    _NotificationData(
      icon: Icons.star_rounded,
      title: 'Scholarship deadline in 5 days',
      subtitle:
          'Review your saved scholarships and prepare essays, transcripts, and English score documents.',
      image: Icons.account_balance,
    ),
    _NotificationData(
      icon: Icons.public,
      title: 'Daily IELTS practice reminder',
      subtitle:
          'Complete one grammar sprint today to protect your learning streak and earn XP.',
      image: Icons.account_balance_outlined,
    ),
    _NotificationData(
      icon: Icons.science,
      title: 'Scholarship Finder update',
      subtitle:
          'You can now filter scholarships by country, level, and open-deadline status.',
      image: Icons.science_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 96,
              child: Row(
                children: [
                  const SizedBox(width: 18),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.chevron_left_rounded, size: 34),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text('Notification',
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 70),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: _items.length + 1,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: Color(0xFF95C2E8)),
                itemBuilder: (context, index) {
                  if (index == 0) return const _NotificationActions();
                  return _NotificationTile(
                      data: _items[index - 1], index: index - 1);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationActions extends StatefulWidget {
  const _NotificationActions();

  @override
  State<_NotificationActions> createState() => _NotificationActionsState();
}

class _NotificationActionsState extends State<_NotificationActions> {
  bool _scheduled = false;

  Future<void> _run(Future<void> Function() action, String message) async {
    await action();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F8FC),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notification Center',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          const Text(
            'Send real device notifications for deadline alerts, study reminders, and app updates.',
            style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: Color(0xFF717880),
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => _run(
                    LocalNotificationService.instance.showScholarshipDeadline,
                    'Deadline notification sent.'),
                icon: const Icon(Icons.event_available_rounded, size: 18),
                label: const Text('Deadline'),
              ),
              FilledButton.icon(
                onPressed: () => _run(
                    LocalNotificationService.instance.showStudyReminder,
                    'Study reminder sent.'),
                icon: const Icon(Icons.school_rounded, size: 18),
                label: const Text('Study'),
              ),
              FilledButton.icon(
                onPressed: () => _run(
                    LocalNotificationService.instance.showFeatureUpdate,
                    'Feature update notification sent.'),
                icon: const Icon(Icons.new_releases_rounded, size: 18),
                label: const Text('Update'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _scheduled,
            activeThumbColor: const Color(0xFF266291),
            title: const Text('Daily study reminder',
                style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('Repeat once per day on this device.'),
            onChanged: (value) async {
              setState(() => _scheduled = value);
              if (value) {
                await _run(
                    LocalNotificationService
                        .instance.scheduleDailyStudyReminder,
                    'Daily reminder scheduled.');
              } else {
                await _run(
                    LocalNotificationService.instance.cancelScheduledReminders,
                    'Daily reminder turned off.');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.data, required this.index});
  final _NotificationData data;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFD9ECFF),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(data.icon, size: 16, color: const Color(0xFF3D82E6)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(data.title,
                          style: const TextStyle(
                              fontSize: 15,
                              height: 1.25,
                              fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(data.subtitle,
                    style: const TextStyle(fontSize: 11, height: 1.45)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 142,
            height: 88,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: index == 0
                    ? const [Color(0xFFF8F5F0), Color(0xFF78B95D)]
                    : index == 1
                        ? const [Color(0xFF69B9F1), Color(0xFFC2D9EE)]
                        : const [Color(0xFF122B5B), Color(0xFFD5E9FF)],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  bottom: -8,
                  child: Icon(data.image,
                      size: 74, color: Colors.white.withValues(alpha: 0.74)),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: Icon(data.image,
                      size: 28, color: const Color(0xFF203D44)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationData {
  const _NotificationData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.image,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final IconData image;
}
