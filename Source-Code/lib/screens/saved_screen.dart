import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../data/guide_repository.dart';
import '../widgets/guide_card.dart';
import 'guide_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  final AppState appState;
  const SavedScreen({super.key, required this.appState});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  @override
  Widget build(BuildContext context) {
    final saved = GuideRepository.guides.where((g) => widget.appState.isBookmarked(g.id)).toList();
    final vehicle = widget.appState.activeVehicle;
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Guides')),
      body: saved.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bookmark_border, size: 72, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No saved guides', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('Bookmark a guide to find it quickly here.', textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: saved.length,
              itemBuilder: (context, i) {
                final g = saved[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GuideCard(
                    guide: g,
                    vehicle: vehicle,
                    isBookmarked: true,
                    onBookmark: () => setState(() => widget.appState.toggleBookmark(g.id)),
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => GuideDetailScreen(appState: widget.appState, guide: g)));
                      setState(() {});
                    },
                  ),
                );
              },
            ),
    );
  }
}
