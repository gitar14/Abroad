import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/university.dart';
import '../../providers/tools_provider.dart';
import '../../providers/university_provider.dart';
import '../../services/local/database_helper.dart';
import '../widgets/figma_primitives.dart';

class InfoScreen extends ConsumerStatefulWidget {
  const InfoScreen({super.key});

  @override
  ConsumerState<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends ConsumerState<InfoScreen> {
  final _countryController = TextEditingController(text: 'United Kingdom');
  String _searchCountry = '';
  String? _offlineNoticeShownForQuery;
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
        if (_searchCountry.isNotEmpty) {
          ref.invalidate(universitySearchProvider(_searchCountry));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Shake detected. Refreshing universities...')),
            );
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _accelerometerSub?.cancel();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _bookmarkUniversity(University university) async {
    final status =
        await DatabaseHelper.instance.insertBookmarkedUniversity(university);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(status == BookmarkInsertStatus.duplicate
              ? 'Already bookmarked'
              : 'Bookmarked!')),
    );
  }

  Future<void> _openWebsite(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open website')));
    }
  }

  void _search() {
    final value = _countryController.text.trim();
    if (value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please input a country')));
      return;
    }
    setState(() => _searchCountry = value);
  }

  Future<void> _showCurrencyConverter() async {
    final amountController = TextEditingController(text: '1000000');
    String from = 'IDR';
    String to = 'USD';
    double? result;
    String? error;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> convert() async {
              try {
                final amount =
                    double.tryParse(amountController.text.trim()) ?? 0;
                final rates =
                    await ref.read(studyToolsServiceProvider).fetchUsdRates();
                final usd = amount / (rates[from] ?? 1);
                result = usd * (rates[to] ?? 1);
                error = null;
              } catch (_) {
                error = 'Could not load currency API.';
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
                    decoration: const InputDecoration(labelText: 'Amount'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                          child: _CurrencyDropdown(
                              value: from,
                              onChanged: (v) =>
                                  setDialogState(() => from = v))),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _CurrencyDropdown(
                              value: to,
                              onChanged: (v) => setDialogState(() => to = v))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (result != null)
                    Text('${result!.toStringAsFixed(2)} $to',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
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
        );
      },
    );
  }

  Future<void> _showTimezoneConverter() async {
    final zones = await ref.read(studyToolsServiceProvider).fetchTimezones();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Timezone Converter'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in zones.entries)
              ListTile(
                dense: true,
                leading: const Icon(Icons.schedule, color: Color(0xFF3D82E6)),
                title: Text(entry.key),
                subtitle:
                    Text(TimeOfDay.fromDateTime(entry.value).format(context)),
              ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchResult = _searchCountry.trim().isEmpty
        ? null
        : ref.watch(universitySearchProvider(_searchCountry.trim()));

    return FigmaGradientScaffold(
      showTopCircle: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          const AbroadPageHeader(
              title: 'Explore Abroad',
              subtitle: 'Find universities, maps, currency, and timezone'),
          const SizedBox(height: 14),
          _SearchBar(controller: _countryController, onSearch: _search),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ToolCard(
                  icon: Icons.currency_exchange,
                  title: 'Currency',
                  subtitle: 'IDR, USD, GBP, JPY',
                  onTap: _showCurrencyConverter,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ToolCard(
                  icon: Icons.schedule,
                  title: 'Timezone',
                  subtitle: 'WIB, WITA, WIT, London',
                  onTap: _showTimezoneConverter,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const FigmaSectionCard(
            title: 'Shake to Refresh',
            subtitle: 'Accelerometer gesture refreshes the university list.',
            trailing: Icon(Icons.vibration, color: Color(0xFF3D82E6)),
          ),
          const SizedBox(height: 8),
          if (searchResult == null)
            const _EmptyExploreState()
          else
            searchResult.when(
              data: (universities) => _UniversityResults(
                country: _searchCountry,
                universities: universities,
                onBookmark: _bookmarkUniversity,
                onOpenWebsite: _openWebsite,
                onOpenMap: () => context.push('/map', extra: universities),
                onOfflineNotice: () {
                  final usedOffline =
                      ref.read(universityServiceProvider).lastSearchUsedOffline;
                  if (usedOffline &&
                      _offlineNoticeShownForQuery != _searchCountry) {
                    _offlineNoticeShownForQuery = _searchCountry;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Showing offline results')));
                    });
                  }
                },
              ),
              loading: () => const Padding(
                padding: EdgeInsets.only(top: 36),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.only(top: 26),
                child: Text('Error: $error'),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.onSearch});
  final TextEditingController controller;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.76),
          borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Search country',
                prefixIcon: Icon(Icons.search),
                border: InputBorder.none,
              ),
              onSubmitted: (_) => onSearch(),
            ),
          ),
          IconButton.filled(
              onPressed: onSearch,
              icon: const Icon(Icons.arrow_forward_rounded)),
        ],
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFD9ECFF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFB8DCF7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF3D82E6)),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(subtitle,
                style: const TextStyle(fontSize: 11, color: Color(0xFF567184))),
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

class _EmptyExploreState extends StatelessWidget {
  const _EmptyExploreState();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(20)),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('University Finder',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          SizedBox(height: 8),
          Text(
              'Search by country to load universities from the Universities API, bookmark favorites, and open them on the map.'),
        ],
      ),
    );
  }
}

class _UniversityResults extends StatelessWidget {
  const _UniversityResults({
    required this.country,
    required this.universities,
    required this.onBookmark,
    required this.onOpenWebsite,
    required this.onOpenMap,
    required this.onOfflineNotice,
  });

  final String country;
  final List<University> universities;
  final ValueChanged<University> onBookmark;
  final ValueChanged<String> onOpenWebsite;
  final VoidCallback onOpenMap;
  final VoidCallback onOfflineNotice;

  @override
  Widget build(BuildContext context) {
    onOfflineNotice();

    if (universities.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 28),
        child: Center(child: Text('No universities found.')),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: Text('$country Universities',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800))),
            FilledButton.icon(
                onPressed: onOpenMap,
                icon: const Icon(Icons.map_outlined),
                label: const Text('Map')),
          ],
        ),
        const SizedBox(height: 10),
        for (final university in universities.take(12))
          _UniversityCard(
              university: university,
              onBookmark: onBookmark,
              onOpenWebsite: onOpenWebsite),
      ],
    );
  }
}

class _UniversityCard extends StatelessWidget {
  const _UniversityCard(
      {required this.university,
      required this.onBookmark,
      required this.onOpenWebsite});
  final University university;
  final ValueChanged<University> onBookmark;
  final ValueChanged<String> onOpenWebsite;

  @override
  Widget build(BuildContext context) {
    final firstWebsite =
        university.webPages.isNotEmpty ? university.webPages.first : '';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB8DCF7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white,
            child:
                Icon(Icons.account_balance, size: 20, color: Color(0xFF3D82E6)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(university.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 4),
                Text(university.country,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF567184))),
                if (firstWebsite.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => onOpenWebsite(firstWebsite),
                    child: Text(
                      firstWebsite,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF3D82E6),
                          decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
              onPressed: () => onBookmark(university),
              icon: const Icon(Icons.bookmark_border_rounded)),
        ],
      ),
    );
  }
}
