import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  static const _items = [
    _NotificationData(
      icon: Icons.star_rounded,
      title: 'Study at Stanford: Fully Funded Opportunity!',
      subtitle:
          'Study at a World-Class University with this Summer Fellowship Program!',
      image: Icons.account_balance,
    ),
    _NotificationData(
      icon: Icons.public,
      title: 'Achieve Your Dreams with the Chevening Scholarship!',
      subtitle:
          'Join an exclusive global network of leaders by studying a fully funded Master degree in the UK.',
      image: Icons.account_balance_outlined,
    ),
    _NotificationData(
      icon: Icons.science,
      title: 'Unlock Innovation with an Internship at CERN!',
      subtitle:
          'Step into the world of STEM with CERN prestigious Internship Program in Geneva, Switzerland.',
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
                itemCount: _items.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: Color(0xFF95C2E8)),
                itemBuilder: (context, index) =>
                    _NotificationTile(data: _items[index], index: index),
              ),
            ),
          ],
        ),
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
