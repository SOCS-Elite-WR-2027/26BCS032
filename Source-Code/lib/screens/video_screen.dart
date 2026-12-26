import 'package:flutter/material.dart';
import '../models/guide.dart';
import '../app/theme.dart';

class VideoScreen extends StatefulWidget {
  final MaintenanceGuide guide;
  final bool captionsEnabled;
  const VideoScreen({super.key, required this.guide, required this.captionsEnabled});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  bool _loading = true;
  bool _failed = false;
  bool _playing = false;
  int _selectedSection = 0;
  double _position = 0.0;
  bool _showCaptions = true;

  List<_VideoSection> get _sections => [
        _VideoSection('Overview', 'What this maintenance area is and why it matters.', 0.0),
        _VideoSection('Safety first', 'Key safety checks before you start.', 0.25),
        _VideoSection('Tools & parts', 'Tools and vehicle-specific parts to confirm.', 0.5),
        _VideoSection('Step-by-step (demo)', 'Educational demonstration only — confirm with your owner manual.', 0.75),
      ];

  @override
  void initState() {
    super.initState();
    _showCaptions = widget.captionsEnabled;
    _simulateLoad();
  }

  Future<void> _simulateLoad() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    // Simulate a "no bundled video available" but provide a functional resource interface
    setState(() {
      _loading = false;
      _failed = false; // we show a working demo player UI
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.guide;
    return Scaffold(
      appBar: AppBar(title: const Text('Video Guide')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _playerArea(g),
          const SizedBox(height: 12),
          _controls(),
          const SizedBox(height: 16),
          _sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppTheme.cautionYellow, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text('Sample / Demonstration Content',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'This is a labelled sample video-learning interface. No generic footage is presented as vehicle-specific instructions. '
                  'For ${g.title.toLowerCase()}, always follow the official owner manual for your exact vehicle. '
                  'If a real, licensed, vehicle-specific video is added later, it will appear here with its source.',
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Step-linked sections', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ...List.generate(_sections.length, (i) {
            final s = _sections[i];
            final selected = i == _selectedSection;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: selected ? AppTheme.electricBlue : Colors.transparent),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: selected ? AppTheme.electricBlue : Colors.grey.shade300,
                  foregroundColor: selected ? Colors.white : Colors.black87,
                  child: Text('${i + 1}'),
                ),
                title: Text(s.title),
                subtitle: Text(s.caption),
                trailing: Icon(selected && _playing ? Icons.pause_circle : Icons.play_circle_outline,
                    color: AppTheme.electricBlue),
                onTap: () {
                  setState(() {
                    _selectedSection = i;
                    _position = s.position;
                    _playing = true;
                  });
                },
              ),
            );
          }),
          const SizedBox(height: 12),
          _sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Video resources (external, when available)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text(
                  'No bundled real video is included in this offline demo build. When you have connectivity, you can consult manufacturer owner resources for your vehicle.',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 8),
                ...g.sources.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• ${s.name}${s.urlNote.isNotEmpty ? " — ${s.urlNote}" : ""}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.midGrey)),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_failed)
            Card(
              color: AppTheme.dangerRed.withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    const Text('Video could not be loaded. Check your connection or try again later.'),
                    const SizedBox(height: 8),
                    ElevatedButton(onPressed: _simulateLoad, child: const Text('Retry')),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _playerArea(MaintenanceGuide g) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D1B2A),
          borderRadius: BorderRadius.circular(16),
        ),
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _iconFor(g.category),
                          size: 56,
                          color: Colors.white54,
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            g.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.cautionYellow.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.cautionYellow),
                          ),
                          child: const Text('DEMO / EDUCATIONAL', style: TextStyle(color: AppTheme.cautionYellow, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _playing ? 'Playing: ${_sections[_selectedSection].title}' : 'Paused',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  if (_showCaptions)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 40,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          _sections[_selectedSection].caption,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ),
                    ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => setState(() => _playing = !_playing),
                            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, color: Colors.white),
                          ),
                          Expanded(
                            child: Slider(
                              value: _position,
                              onChanged: (v) => setState(() {
                                _position = v;
                                _selectedSection = (v * (_sections.length - 1)).round().clamp(0, _sections.length - 1);
                              }),
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _showCaptions = !_showCaptions),
                            icon: Icon(_showCaptions ? Icons.closed_caption : Icons.closed_caption_disabled, color: Colors.white),
                            tooltip: 'Toggle captions',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _controls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: () => setState(() {
            _selectedSection = (_selectedSection - 1).clamp(0, _sections.length - 1);
            _position = _sections[_selectedSection].position;
          }),
          icon: const Icon(Icons.skip_previous),
          label: const Text('Prev'),
        ),
        const SizedBox(width: 12),
        ElevatedButton.icon(
          onPressed: () => setState(() => _playing = !_playing),
          icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
          label: Text(_playing ? 'Pause' : 'Play'),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: () => setState(() {
            _selectedSection = (_selectedSection + 1).clamp(0, _sections.length - 1);
            _position = _sections[_selectedSection].position;
          }),
          icon: const Icon(Icons.skip_next),
          label: const Text('Next'),
        ),
      ],
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Card(child: Padding(padding: const EdgeInsets.all(14), child: child));
  }

  IconData _iconFor(GuideCategory c) {
    switch (c) {
      case GuideCategory.wiperBlades:
        return Icons.wb_auto_outlined;
      case GuideCategory.coolant:
        return Icons.thermostat_outlined;
      case GuideCategory.bulbs:
        return Icons.lightbulb_outline;
      case GuideCategory.battery:
        return Icons.battery_charging_full_outlined;
    }
  }
}

class _VideoSection {
  final String title;
  final String caption;
  final double position;
  _VideoSection(this.title, this.caption, this.position);
}
