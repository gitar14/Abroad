import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmap;
import 'package:url_launcher/url_launcher.dart';

import '../../models/scholarship.dart';

class ScholarshipDetailScreen extends StatelessWidget {
  const ScholarshipDetailScreen({super.key, required this.scholarship});

  final Scholarship scholarship;

  Future<void> _openApplyUrl() async {
    final uri = Uri.tryParse(scholarship.url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openDirections() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${scholarship.latitude},${scholarship.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final requirements = scholarship.requirements.isEmpty
        ? const [
            ScholarshipRequirement(
                title: 'Academic Record', detail: 'Strong transcript and GPA'),
            ScholarshipRequirement(
                title: 'Motivation', detail: 'Clear study and career goals'),
            ScholarshipRequirement(
                title: 'Language Proof', detail: 'IELTS/TOEFL if required'),
          ]
        : scholarship.requirements;
    final dates = scholarship.importantDates.isEmpty
        ? {'Application Deadline': scholarship.deadlineLabel}
        : scholarship.importantDates;
    final position = gmap.LatLng(scholarship.latitude, scholarship.longitude);

    return Scaffold(
      backgroundColor: const Color(0xFFEFF7FF),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: FilledButton.icon(
            onPressed: _openApplyUrl,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('Apply Now'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF7DB8ED),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(58),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 270,
            pinned: true,
            backgroundColor: const Color(0xFFEFF7FF),
            foregroundColor: const Color(0xFF0D1C2E),
            title: const Text('abroad',
                style: TextStyle(
                    color: Color(0xFF0067A8), fontWeight: FontWeight.w900)),
            flexibleSpace: FlexibleSpaceBar(
              background: _HeroHeader(scholarship: scholarship),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _MapCard(
                    position: position,
                    scholarship: scholarship,
                    onDirections: _openDirections,
                  ),
                  const SizedBox(height: 32),
                  const Text('About the Scholarship',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  Text(
                    scholarship.about ?? scholarship.summary,
                    style: const TextStyle(
                        fontSize: 16,
                        height: 1.55,
                        color: Color(0xFF172435),
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.payments_outlined,
                          label: 'Total Funding',
                          value: scholarship.fundingLabel,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.public_rounded,
                          label: 'Scope',
                          value: scholarship.scopeLabel,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text('Key Requirements',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  for (final item in requirements)
                    _RequirementRow(requirement: item),
                  const SizedBox(height: 22),
                  _DatesCard(dates: dates),
                  const SizedBox(height: 18),
                  Center(
                    child: Text(
                      'Estimated completion time: ${scholarship.completionTime}',
                      style: const TextStyle(
                          color: Color(0xFF697888),
                          fontSize: 12,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.scholarship});

  final Scholarship scholarship;

  @override
  Widget build(BuildContext context) {
    final image = scholarship.heroImageAsset ?? 'assets/images/article.png';
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(image, fit: BoxFit.cover),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.05),
                Colors.black.withValues(alpha: 0.72),
              ],
            ),
          ),
        ),
        Positioned(
          left: 18,
          right: 18,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Chip(
                label: Text(scholarship.level),
                visualDensity: VisualDensity.compact,
                backgroundColor: const Color(0xFFCDE8FF),
                labelStyle: const TextStyle(
                    color: Color(0xFF004D7D), fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                scholarship.name,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    height: 1.05),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapCard extends StatelessWidget {
  const _MapCard({
    required this.position,
    required this.scholarship,
    required this.onDirections,
  });

  final gmap.LatLng position;
  final Scholarship scholarship;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              color: Color(0x12000000), blurRadius: 18, offset: Offset(0, 8))
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: SizedBox(
              height: 150,
              child: gmap.GoogleMap(
                initialCameraPosition:
                    gmap.CameraPosition(target: position, zoom: 11),
                markers: {
                  gmap.Marker(
                    markerId: gmap.MarkerId(scholarship.name),
                    position: position,
                    infoWindow: gmap.InfoWindow(
                      title: scholarship.provider,
                      snippet: scholarship.locationName,
                    ),
                  ),
                },
                liteModeEnabled: true,
                zoomControlsEnabled: false,
                myLocationButtonEnabled: false,
                mapToolbarEnabled: false,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(scholarship.locationName,
                          style: const TextStyle(
                              color: Color(0xFF0067A8),
                              fontWeight: FontWeight.w900)),
                      Text(
                          '${scholarship.locationCountry}\n${scholarship.provider}',
                          style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF566575),
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: onDirections,
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('Directions'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 14)],
      ),
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFE2F1FF),
            child: Icon(icon, color: const Color(0xFF0067A8)),
          ),
          const Spacer(),
          Text(label,
              style: const TextStyle(
                  color: Color(0xFF697888),
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(value,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({required this.requirement});

  final ScholarshipRequirement requirement;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFE2F1FF),
            child:
                Icon(Icons.school_outlined, color: Color(0xFF0067A8), size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(requirement.title,
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                Text(requirement.detail,
                    style: const TextStyle(fontSize: 12, height: 1.25)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DatesCard extends StatelessWidget {
  const _DatesCard({required this.dates});

  final Map<String, String> dates;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFCFE7FF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.calendar_month, color: Color(0xFF0067A8)),
              ),
              SizedBox(width: 12),
              Text('Important Dates',
                  style: TextStyle(
                      color: Color(0xFF005D96), fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 12),
          for (final entry in dates.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  Expanded(
                    child: Text(entry.key,
                        style: const TextStyle(
                            color: Color(0xFF4A7EA7),
                            fontWeight: FontWeight.w700)),
                  ),
                  Text(entry.value,
                      style: const TextStyle(
                          color: Color(0xFF005D96),
                          fontWeight: FontWeight.w900)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
