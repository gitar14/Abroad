import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../../models/scholarship.dart';
import '../../providers/tools_provider.dart';

class InfoScreen extends ConsumerStatefulWidget {
  const InfoScreen({super.key});

  @override
  ConsumerState<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends ConsumerState<InfoScreen> {
  final _searchController = TextEditingController();
  String _country = 'Any';
  String _level = 'Any';
  String _deadline = 'Any';
  List<Scholarship> _apiResults = const [];
  String? _error;
  bool _isLoading = false;
  StreamSubscription<AccelerometerEvent>? _accelerometerSub;
  DateTime _lastShakeAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _accelerometerSub = accelerometerEventStream().listen((event) {
      final movement = event.x.abs() + event.y.abs() + event.z.abs();
      if (movement > 30 &&
          DateTime.now().difference(_lastShakeAt).inSeconds > 2) {
        _lastShakeAt = DateTime.now();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Accelerometer detected a shake. Refreshing scholarships...'),
              duration: Duration(seconds: 2),
            ),
          );
        }
        _searchScholarships();
      }
    });
    Future.microtask(_searchScholarships);
  }

  @override
  void dispose() {
    _accelerometerSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchScholarships() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await ref.read(scholarshipServiceProvider).search(
            query: _searchController.text.trim(),
            country: _country,
            level: _level,
            deadline: _deadline,
          );
      if (!mounted) return;
      setState(() => _apiResults = data);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showCurrencyConverter() async {
    final amountController = TextEditingController(text: '1000000');
    String from = 'IDR';
    String to = 'USD';
    double? result;
    String? error;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          Future<void> convert() async {
            try {
              final amount = double.tryParse(amountController.text.trim()) ?? 0;
              final rates =
                  await ref.read(studyToolsServiceProvider).fetchUsdRates();
              final usd = amount / (rates[from] ?? 1);
              result = usd * (rates[to] ?? 1);
              error = null;
            } catch (_) {
              error = 'Currency rates are unavailable. Please try again.';
            }
            setDialogState(() {});
          }

          return AlertDialog(
            title: const Text('Currency Converter'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Amount')),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _CurrencyDropdown(
                            value: from,
                            onChanged: (v) => setDialogState(() => from = v))),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _CurrencyDropdown(
                            value: to,
                            onChanged: (v) => setDialogState(() => to = v))),
                  ],
                ),
                const SizedBox(height: 16),
                if (result != null)
                  Text('${result!.toStringAsFixed(2)} $to',
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF266291))),
                if (error != null)
                  Text(error!, style: const TextStyle(color: Colors.red)),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close')),
              FilledButton(onPressed: convert, child: const Text('Convert')),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showTimezoneConverter() async {
    final zones = await ref.read(studyToolsServiceProvider).fetchTimezones();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 26),
        titlePadding: const EdgeInsets.fromLTRB(26, 24, 20, 18),
        contentPadding: const EdgeInsets.fromLTRB(26, 0, 26, 20),
        title: Row(
          children: [
            const Icon(Icons.schedule, color: Color(0xFF266291)),
            const SizedBox(width: 12),
            const Expanded(
                child: Text('Timezone Converter',
                    style: TextStyle(fontWeight: FontWeight.w900))),
            IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in zones.entries)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: const Color(0xFFEFF4FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFC1C7D0))),
                child: Row(
                  children: [
                    Expanded(
                        child: Text(entry.key,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800))),
                    Text(TimeOfDay.fromDateTime(entry.value).format(context),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF266291))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFilters() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Filter scholarships',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 16),
              _FilterDropdown(
                  label: 'Country',
                  value: _country,
                  values: const [
                    'Any',
                    'UK',
                    'USA',
                    'Global',
                    'Europe',
                    'Australia',
                    'New Zealand',
                    'Japan',
                    'Germany',
                    'Korea',
                    'Canada',
                    'Sweden',
                    'China',
                  ],
                  onChanged: (v) => setSheetState(() => _country = v)),
              const SizedBox(height: 12),
              _FilterDropdown(
                  label: 'Level',
                  value: _level,
                  values: const [
                    'Any',
                    'Undergraduate',
                    'Master',
                    'Postgraduate',
                    'PhD'
                  ],
                  onChanged: (v) => setSheetState(() => _level = v)),
              const SizedBox(height: 12),
              _FilterDropdown(
                  label: 'Deadline',
                  value: _deadline,
                  values: const ['Any', 'Open only'],
                  onChanged: (v) => setSheetState(() => _deadline = v)),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _searchScholarships();
                  },
                  style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF266291),
                      foregroundColor: Colors.white),
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  List<Scholarship> get _visibleScholarships => _apiResults;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
          children: [
            Row(
              children: [
                IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.menu, color: Color(0xFF1EA7F2))),
                const Expanded(
                    child: Text('abroad',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1EA7F2)))),
                const CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(0xFFD9ECFF),
                    child:
                        Icon(Icons.person, size: 18, color: Color(0xFF266291))),
              ],
            ),
            const SizedBox(height: 36),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search scholarships or keywords',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFC1C7D0))),
                    ),
                    onSubmitted: (_) => _searchScholarships(),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 56,
                  width: 56,
                  child: FilledButton(
                    onPressed: _showFilters,
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF266291),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    child: const Icon(Icons.tune),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!,
                  style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
            const SizedBox(height: 34),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F3FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC7E4FF)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.screen_rotation_alt_rounded,
                      color: Color(0xFF266291)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Sensor active: shake your phone to refresh scholarship results.',
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF34536A),
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Quick Tools',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0D1C2E))),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _ToolCard(
                        icon: Icons.currency_exchange,
                        title: 'Currency\nConverter',
                        subtitle: 'Real-time rates',
                        onTap: _showCurrencyConverter)),
                const SizedBox(width: 10),
                Expanded(
                    child: _ToolCard(
                        icon: Icons.schedule,
                        title: 'Timezone\nConverter',
                        subtitle: 'Global clock',
                        onTap: _showTimezoneConverter)),
              ],
            ),
            const SizedBox(height: 36),
            Row(
              children: [
                const Expanded(
                    child: Text('Popular Scholarships',
                        style: TextStyle(
                            fontSize: 25, fontWeight: FontWeight.w900))),
                TextButton(
                    onPressed: _searchScholarships,
                    child: Text(_isLoading ? 'Loading...' : 'View All')),
              ],
            ),
            const SizedBox(height: 8),
            for (final item in _visibleScholarships)
              _ScholarshipCard(item: item),
            if (!_isLoading && _visibleScholarships.isEmpty)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'No scholarships match your search yet. Try another keyword, country, or level.',
                  style: TextStyle(
                    color: Color(0xFF717880),
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 158,
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(color: Color(0x0F000000), blurRadius: 12)
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: const Color(0xFFE6EEFF),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: const Color(0xFF266291)),
            ),
            const Spacer(),
            Text(title,
                style: const TextStyle(
                    fontSize: 16, height: 1.15, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(subtitle,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF717880),
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _ScholarshipCard extends StatelessWidget {
  const _ScholarshipCard({required this.item});
  final Scholarship item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/scholarship-detail', extra: item),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 14,
                  offset: Offset(0, 8))
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(10)),
                  child: Image.asset(
                      item.heroImageAsset ?? 'assets/images/article.png',
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Chip(
                      label: Text(item.country.toUpperCase()),
                      avatar: const Icon(Icons.star_border, size: 16),
                      backgroundColor: Colors.white),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 22, 26, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0D1C2E))),
                  const SizedBox(height: 8),
                  Text(item.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          color: Color(0xFF717880),
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Icon(Icons.event, color: Colors.red, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text('Deadline: ${item.deadlineLabel}',
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w700))),
                      FilledButton(
                        onPressed: () =>
                            context.push('/scholarship-detail', extra: item),
                        style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF87BDF1),
                            foregroundColor: const Color(0xFF004C79),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            minimumSize: const Size(0, 38)),
                        child: const Text('Details'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencyDropdown extends StatelessWidget {
  const _CurrencyDropdown({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      items: const ['IDR', 'USD', 'GBP', 'JPY']
          .map((currency) =>
              DropdownMenuItem(value: currency, child: Text(currency)))
          .toList(),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown(
      {required this.label,
      required this.value,
      required this.values,
      required this.onChanged});
  final String label;
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: values
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}
