import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../data/guide_repository.dart';
import '../models/guide.dart';
import '../widgets/guide_card.dart';
import 'guide_detail_screen.dart';

class GuidesScreen extends StatefulWidget {
  final AppState appState;
  const GuidesScreen({super.key, required this.appState});

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  String _query = '';
  GuideCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.appState.activeVehicle;
    final guides = GuideRepository.guides.where((g) {
      final matchesQuery = _query.isEmpty ||
          g.title.toLowerCase().contains(_query.toLowerCase()) ||
          g.shortDescription.toLowerCase().contains(_query.toLowerCase()) ||
          g.categoryLabel.toLowerCase().contains(_query.toLowerCase());
      final matchesFilter = _filter == null || g.category == _filter;
      return matchesQuery && matchesFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Guides'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search guides (e.g. coolant, wiper)...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _filter == null,
                    onSelected: (_) => setState(() => _filter = null),
                  ),
                ),
                ...GuideCategory.values.map((c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(_labelFor(c)),
                        selected: _filter == c,
                        onSelected: (_) => setState(() => _filter = _filter == c ? null : c),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: guides.isEmpty
                ? const Center(child: Text('No guides match your search.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: guides.length,
                    itemBuilder: (context, i) {
                      final g = guides[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GuideCard(
                          guide: g,
                          vehicle: vehicle,
                          isBookmarked: widget.appState.isBookmarked(g.id),
                          onBookmark: () => setState(() => widget.appState.toggleBookmark(g.id)),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GuideDetailScreen(appState: widget.appState, guide: g),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _labelFor(GuideCategory c) {
    switch (c) {
      case GuideCategory.wiperBlades:
        return 'Wiper Blades';
      case GuideCategory.coolant:
        return 'Coolant';
      case GuideCategory.bulbs:
        return 'Bulbs';
      case GuideCategory.battery:
        return 'Battery';
    }
  }
}
