import 'package:flutter/material.dart';
import '../models/guide.dart';
import '../app/theme.dart';

class ArDemoScreen extends StatefulWidget {
  final MaintenanceGuide guide;
  const ArDemoScreen({super.key, required this.guide});

  @override
  State<ArDemoScreen> createState() => _ArDemoScreenState();
}

class _ArDemoScreenState extends State<ArDemoScreen> {
  bool _permissionRequested = false;
  bool _permissionGranted = false; // simulated - no actual camera plugin
  bool _show2dFallback = true;
  int _selectedMarker = 0;

  List<_ArMarker> get _markers {
    switch (widget.guide.category) {
      case GuideCategory.wiperBlades:
        return const [
          _ArMarker('Wiper arm', 'Spring-loaded arm that holds the blade. Support it to prevent snapping onto glass.', Offset(0.55, 0.28)),
          _ArMarker('Wiper blade', 'Rubber blade that contacts windshield. Check size/attachment in owner manual.', Offset(0.45, 0.52)),
          _ArMarker('Attachment clip', 'Connector type varies by vehicle (hook/pin/bayonet). Confirm before replacing.', Offset(0.52, 0.42)),
        ];
      case GuideCategory.coolant:
        return const [
          _ArMarker('Coolant reservoir', 'Translucent tank with MIN/MAX marks. Check level only when engine is COLD.', Offset(0.35, 0.45)),
          _ArMarker('Radiator cap / pressure cap', 'NEVER open when hot. Pressurized system can cause severe burns.', Offset(0.60, 0.35)),
          _ArMarker('Radiator hose', 'Carries coolant. Look for leaks/cracks when cold. Do not squeeze hot hoses.', Offset(0.50, 0.60)),
        ];
      case GuideCategory.bulbs:
        return const [
          _ArMarker('Headlight housing', 'Contains bulb/LED unit. Access varies by vehicle; check manual.', Offset(0.30, 0.45)),
          _ArMarker('Bulb connector', 'Power connector. Ensure lights are off and cool before handling.', Offset(0.55, 0.50)),
          _ArMarker('Tail light assembly', 'Brake/indicator/reverse bulbs. Use approved bulb type only.', Offset(0.72, 0.55)),
        ];
      case GuideCategory.battery:
        return const [
          _ArMarker('Positive terminal (+)', 'Usually red cover/marking. Do not short with metal tools.', Offset(0.40, 0.40)),
          _ArMarker('Negative terminal (-)', 'Usually black marking. Follow manufacturer instructions for any work.', Offset(0.60, 0.40)),
          _ArMarker('Battery hold-down', 'Secures battery. A loose battery can be damaged or cause issues.', Offset(0.50, 0.62)),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final markers = _markers;
    final selected = markers[_selectedMarker.clamp(0, markers.length - 1)];
    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Guidance (Demo)'),
        actions: [
          IconButton(
            tooltip: _show2dFallback ? 'Show AR view' : 'Show 2D fallback',
            icon: Icon(_show2dFallback ? Icons.view_in_ar : Icons.image_outlined),
            onPressed: () => setState(() => _show2dFallback = !_show2dFallback),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _notice(),
          const SizedBox(height: 12),
          if (!_show2dFallback) _arSimulation(markers, selected) else _fallback2d(markers, selected),
          const SizedBox(height: 12),
          _markerInfo(selected),
          const SizedBox(height: 12),
          const Text('Component markers', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ...List.generate(markers.length, (i) {
            final m = markers[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: i == _selectedMarker ? AppTheme.electricBlue : Colors.transparent),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.electricBlue.withValues(alpha: 0.15),
                  child: Text('${i + 1}', style: const TextStyle(color: AppTheme.electricBlue, fontWeight: FontWeight.bold)),
                ),
                title: Text(m.label),
                subtitle: Text(m.description),
                onTap: () => setState(() => _selectedMarker = i),
              ),
            );
          }),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                '2D fallback: If your device does not support AR or camera permission is denied, you can still use this labelled diagram view. No automatic part recognition is performed.',
                style: TextStyle(fontSize: 13, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _notice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cautionYellow.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cautionYellow),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.view_in_ar_outlined, color: AppTheme.cautionYellow),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'SIMULATED AR DEMO (labelled). This shows manually placed markers on a mock diagram. '
              'It does NOT automatically recognize real parts or confirm exact component identity. '
              'Always verify using your owner manual.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arSimulation(List<_ArMarker> markers, _ArMarker selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Camera / AR permission', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text(
                  'A real AR mode would request camera permission only now. This demo uses a simulated camera view so it works on any device without camera access or ARCore.',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 10),
                if (!_permissionRequested)
                  ElevatedButton.icon(
                    onPressed: () => setState(() {
                      _permissionRequested = true;
                      _permissionGranted = true; // simulated grant
                    }),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Simulate camera permission request'),
                  )
                else
                  Row(
                    children: [
                      Icon(_permissionGranted ? Icons.check_circle : Icons.cancel, color: _permissionGranted ? AppTheme.successGreen : AppTheme.dangerRed),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _permissionGranted
                              ? 'Permission granted (simulated). Showing labelled AR overlay demo.'
                              : 'Permission denied. Use the 2D fallback view below.',
                        ),
                      ),
                      if (_permissionGranted)
                        TextButton(
                          onPressed: () => setState(() {
                            _permissionGranted = false;
                          }),
                          child: const Text('Simulate deny'),
                        )
                      else
                        TextButton(
                          onPressed: () => setState(() {
                            _permissionGranted = true;
                          }),
                          child: const Text('Simulate allow'),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 4 / 3,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF263238), Color(0xFF455A64)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              border: Border.all(color: AppTheme.electricBlue, width: 2),
            ),
            child: Stack(
              children: [
                // Mock "camera view" background
                Positioned.fill(
                  child: CustomPaint(painter: _MockVehiclePainter(category: widget.guide.category)),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, color: Colors.red, size: 10),
                        SizedBox(width: 6),
                        Text('SIMULATED CAMERA VIEW', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                if (_permissionGranted)
                  ...List.generate(markers.length, (i) {
                    final m = markers[i];
                    final isSel = i == _selectedMarker;
                    return Positioned(
                      left: m.pos.dx * MediaQuery.of(context).size.width * 0.85,
                      top: m.pos.dy * 220,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedMarker = i),
                        child: Column(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isSel ? AppTheme.electricBlue : AppTheme.cautionYellow,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: Center(child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))),
                            ),
                            if (isSel)
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(4)),
                                child: Text(m.label, style: const TextStyle(color: Colors.white, fontSize: 10)),
                              ),
                          ],
                        ),
                      ),
                    );
                  })
                else
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.all(24),
                      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
                      child: const Text(
                        'Camera permission not granted. Use the 2D fallback view or allow permission to see the simulated overlay.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                    child: const Text('No auto-recognition', style: TextStyle(color: Colors.white70, fontSize: 10)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _fallback2d(List<_ArMarker> markers, _ArMarker selected) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _MockVehiclePainter(category: widget.guide.category, light: true))),
            ...List.generate(markers.length, (i) {
              final m = markers[i];
              final isSel = i == _selectedMarker;
              return Positioned(
                left: m.pos.dx * (MediaQuery.of(context).size.width - 64),
                top: m.pos.dy * 200,
                child: GestureDetector(
                  onTap: () => setState(() => _selectedMarker = i),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isSel ? AppTheme.electricBlue : AppTheme.cautionYellow,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                    ),
                    child: Center(child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  ),
                ),
              );
            }),
            Positioned(
              left: 10,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.navy, borderRadius: BorderRadius.circular(6)),
                child: const Text('2D LABELLED DIAGRAM (FALLBACK)', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _markerInfo(_ArMarker m) {
    return Card(
      color: AppTheme.electricBlue.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppTheme.electricBlue)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.place, color: AppTheme.electricBlue),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.label, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(m.description, style: const TextStyle(height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArMarker {
  final String label;
  final String description;
  final Offset pos; // relative 0-1
  const _ArMarker(this.label, this.description, this.pos);
}

class _MockVehiclePainter extends CustomPainter {
  final GuideCategory category;
  final bool light;
  _MockVehiclePainter({required this.category, this.light = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (light ? Colors.blueGrey : Colors.white).withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final fill = Paint()
      ..color = (light ? Colors.blueGrey : Colors.white).withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    // Draw a simple generic car/component silhouette depending on category
    switch (category) {
      case GuideCategory.wiperBlades:
        // windshield shape
        final windshield = RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.15, size.height * 0.2, size.width * 0.7, size.height * 0.5),
          const Radius.circular(20),
        );
        canvas.drawRRect(windshield, fill);
        canvas.drawRRect(windshield, paint);
        // wiper arm
        canvas.drawLine(Offset(size.width * 0.5, size.height * 0.75), Offset(size.width * 0.35, size.height * 0.45), paint..strokeWidth = 4);
        canvas.drawLine(Offset(size.width * 0.5, size.height * 0.75), Offset(size.width * 0.65, size.height * 0.48), paint);
        // blade
        canvas.drawLine(Offset(size.width * 0.25, size.height * 0.45), Offset(size.width * 0.65, size.height * 0.5), paint..strokeWidth = 6);
        break;
      case GuideCategory.coolant:
        // engine bay box
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.1, size.height * 0.15, size.width * 0.8, size.height * 0.7), const Radius.circular(12)), fill);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.1, size.height * 0.15, size.width * 0.8, size.height * 0.7), const Radius.circular(12)), paint);
        // reservoir
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.25, size.height * 0.35, size.width * 0.15, size.height * 0.25), const Radius.circular(6)), paint..strokeWidth = 2);
        // radiator cap
        canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.32), 18, paint);
        // hose
        final path = Path()..moveTo(size.width * 0.4, size.height * 0.5)..quadraticBezierTo(size.width * 0.5, size.height * 0.7, size.width * 0.65, size.height * 0.55);
        canvas.drawPath(path, paint..style = PaintingStyle.stroke);
        break;
      case GuideCategory.bulbs:
        // car front outline
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.1, size.height * 0.25, size.width * 0.8, size.height * 0.45), const Radius.circular(20)), fill);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.1, size.height * 0.25, size.width * 0.8, size.height * 0.45), const Radius.circular(20)), paint);
        // headlights
        canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.28, size.height * 0.47), width: 70, height: 35), paint);
        canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.72, size.height * 0.47), width: 70, height: 35), paint);
        break;
      case GuideCategory.battery:
        // battery body
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.2, size.height * 0.3, size.width * 0.6, size.height * 0.4), const Radius.circular(8)), fill);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.2, size.height * 0.3, size.width * 0.6, size.height * 0.4), const Radius.circular(8)), paint);
        // terminals
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.33, size.height * 0.24, size.width * 0.1, size.height * 0.08), const Radius.circular(3)), paint);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.57, size.height * 0.24, size.width * 0.1, size.height * 0.08), const Radius.circular(3)), paint);
        // + -
        final tp = TextPainter(textDirection: TextDirection.ltr);
        tp.text = TextSpan(text: '+', style: TextStyle(color: (light ? Colors.red : Colors.redAccent), fontSize: 20, fontWeight: FontWeight.bold));
        tp.layout();
        tp.paint(canvas, Offset(size.width * 0.36, size.height * 0.33));
        tp.text = TextSpan(text: '-', style: TextStyle(color: (light ? Colors.black : Colors.white), fontSize: 24, fontWeight: FontWeight.bold));
        tp.layout();
        tp.paint(canvas, Offset(size.width * 0.60, size.height * 0.32));
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
