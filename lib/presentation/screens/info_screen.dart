import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/university.dart';
import '../../providers/university_provider.dart';
import '../../services/local/database_helper.dart';

class InfoScreen extends ConsumerStatefulWidget {
  const InfoScreen({super.key});

  @override
  ConsumerState<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends ConsumerState<InfoScreen> {
  final _countryController = TextEditingController();
  String _searchCountry = '';
  String? _offlineNoticeShownForQuery;

  @override
  void dispose() {
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _bookmarkUniversity(University university) async {
    final status = await DatabaseHelper.instance.insertBookmarkedUniversity(university);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == BookmarkInsertStatus.duplicate ? 'Already bookmarked' : 'Bookmarked!',
        ),
      ),
    );
  }

  Future<void> _openWebsite(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid website URL')),
      );
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open website')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchResult = _searchCountry.trim().isEmpty
        ? null
        : ref.watch(universitySearchProvider(_searchCountry.trim()));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Explore Abroad', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            _SearchBar(
              controller: _countryController,
              onSearch: () {
                final value = _countryController.text.trim();
                if (value.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please input a country')),
                  );
                  return;
                }
                setState(() => _searchCountry = value);
              },
            ),
            const SizedBox(height: 12),
            if (searchResult == null)
              const Expanded(
                child: Center(
                  child: Text('Search universities by country to see results.'),
                ),
              )
            else
              Expanded(
                child: searchResult.when(
                  data: (universities) {
                    final usedOffline = ref.read(universityServiceProvider).lastSearchUsedOffline;
                    if (usedOffline && _offlineNoticeShownForQuery != _searchCountry) {
                      _offlineNoticeShownForQuery = _searchCountry;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Showing offline results')),
                        );
                      });
                    }

                    if (universities.isEmpty) {
                      return const Center(child: Text('No universities found.'));
                    }
                    return Column(
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: () => context.push('/map', extra: universities),
                            icon: const Icon(Icons.map_outlined),
                            label: const Text('View on Map'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            itemCount: universities.length,
                            itemBuilder: (context, index) {
                              final university = universities[index];
                              final firstWebsite = university.webPages.isNotEmpty ? university.webPages.first : '';
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8F8F8),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: const [
                                    BoxShadow(color: Color(0x11000000), blurRadius: 8, offset: Offset(0, 3)),
                                  ],
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            university.name,
                                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(university.country, style: const TextStyle(fontSize: 12)),
                                          const SizedBox(height: 6),
                                          if (firstWebsite.isEmpty)
                                            const Text('No website', style: TextStyle(fontSize: 12))
                                          else
                                            InkWell(
                                              onTap: () => _openWebsite(firstWebsite),
                                              child: Text(
                                                firstWebsite,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.blue,
                                                  decoration: TextDecoration.underline,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.bookmark_border_rounded),
                                      onPressed: () => _bookmarkUniversity(university),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Text('Error: $error'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onSearch,
  });

  final TextEditingController controller;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Search country (e.g., Indonesia)',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: const Color(0xFFF8F8F8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (_) => onSearch(),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 48,
          child: FilledButton(
            onPressed: onSearch,
            child: const Text('Search'),
          ),
        ),
      ],
    );
  }
}

