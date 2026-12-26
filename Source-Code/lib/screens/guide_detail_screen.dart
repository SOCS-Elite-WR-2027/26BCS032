import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../models/guide.dart';
import '../app/theme.dart';
import 'ar_demo_screen.dart';
import 'video_screen.dart';
import 'maintenance_history_screen.dart';

class GuideDetailScreen extends StatefulWidget {
  final AppState appState;
  final MaintenanceGuide guide;
  const GuideDetailScreen({super.key, required this.appState, required this.guide});

  @override
  State<GuideDetailScreen> createState() => _GuideDetailScreenState();
}

class _GuideDetailScreenState extends State<GuideDetailScreen> {
  int _stepIndex = 0;
  bool _showSteps = false;
  final Map<String, bool> _checkedTools = {};
  final Map<String, bool> _checkedPrereqs = {};
  final Map<String, bool> _checkedSafety = {};
  bool _ackCritical = false;

  MaintenanceGuide get g => widget.guide;
  AppState get app => widget.appState;

  @override
  void initState() {
    super.initState();
    // Require re-acknowledgment on resume
    app.requireReacknowledgement(g.id);
    _stepIndex = app.progressFor(g.id).clamp(0, g.steps.length - 1);
  }

  bool get _allToolsChecked => g.tools.every((t) => _checkedTools[t.name] == true);
  bool get _allPrereqsChecked => g.prerequisites.every((p) => _checkedPrereqs[p] == true);
  bool get _allSafetyChecked => g.safetyChecklist.every((s) => _checkedSafety[s] == true);
  bool get _canStart => _allToolsChecked && _allPrereqsChecked && _allSafetyChecked && _ackCritical;

  @override
  Widget build(BuildContext context) {
    final vehicle = app.activeVehicle;
    final compat = g.compatibilityFor(vehicle?.manufacturer);
    return Scaffold(
      appBar: AppBar(
        title: Text(g.categoryLabel),
        actions: [
          IconButton(
            tooltip: app.isBookmarked(g.id) ? 'Remove bookmark' : 'Save guide',
            icon: Icon(app.isBookmarked(g.id) ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => setState(() => app.toggleBookmark(g.id)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _header(context),
          const SizedBox(height: 12),
          _demoBanner(),
          const SizedBox(height: 12),
          _compatCard(compat, vehicle?.displayName),
          const SizedBox(height: 12),
          _sectionCard(
            context,
            icon: Icons.info_outline,
            title: 'Overview',
            child: Text(g.overview, style: const TextStyle(height: 1.5)),
          ),
          const SizedBox(height: 12),
          _sectionCard(
            context,
            icon: Icons.build_outlined,
            title: 'Required Tools & Protective Equipment',
            child: Column(
              children: g.tools.map((t) => CheckboxListTile(
                    value: _checkedTools[t.name] ?? false,
                    onChanged: (v) => setState(() => _checkedTools[t.name] = v ?? false),
                    title: Text(t.name),
                    secondary: Icon(
                      t.isProtective ? Icons.health_and_safety : Icons.handyman_outlined,
                      color: t.isProtective ? AppTheme.successGreen : AppTheme.electricBlue,
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  )).toList(),
            ),
          ),
          const SizedBox(height: 12),
          _sectionCard(
            context,
            icon: Icons.checklist_outlined,
            title: 'Prerequisites',
            child: Column(
              children: g.prerequisites.map((p) => CheckboxListTile(
                    value: _checkedPrereqs[p] ?? false,
                    onChanged: (v) => setState(() => _checkedPrereqs[p] = v ?? false),
                    title: Text(p),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  )).toList(),
            ),
          ),
          const SizedBox(height: 12),
          _sectionCard(
            context,
            icon: Icons.warning_amber_rounded,
            iconColor: AppTheme.cautionYellow,
            title: 'Safety Checklist (Required)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...g.safetyChecklist.map((s) => CheckboxListTile(
                      value: _checkedSafety[s] ?? false,
                      onChanged: (v) => setState(() => _checkedSafety[s] = v ?? false),
                      title: Text(s),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    )),
                const Divider(),
                ...g.criticalWarnings.map((w) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.error_outline, color: AppTheme.dangerRed, size: 20),
                          const SizedBox(width: 8),
                          Expanded(child: Text(w, style: const TextStyle(color: AppTheme.dangerRed, height: 1.4, fontSize: 13))),
                        ],
                      ),
                    )),
                CheckboxListTile(
                  value: _ackCritical,
                  onChanged: (v) => setState(() => _ackCritical = v ?? false),
                  title: const Text('I have read and understand the critical warnings and will stop if anything is unsafe or unclear.',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _sectionCard(
            context,
            icon: Icons.menu_book_outlined,
            title: 'Owner Manual & Professional Help',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Always refer to your vehicle owner manual for vehicle-specific instructions and specifications.'),
                const SizedBox(height: 8),
                Text(g.professionalHelpNote, style: const TextStyle(height: 1.4)),
                const SizedBox(height: 8),
                ...g.sources.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.source_outlined, size: 16, color: AppTheme.midGrey),
                          const SizedBox(width: 8),
                          Expanded(child: Text('${s.name} (${s.applicableTo}) — ${s.revisionDate}${s.urlNote.isNotEmpty ? "\n${s.urlNote}" : ""}',
                              style: const TextStyle(fontSize: 12, color: AppTheme.midGrey))),
                        ],
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!_showSteps) ...[
            ElevatedButton.icon(
              onPressed: _canStart
                  ? () {
                      app.acknowledgeSafety(g.id);
                      setState(() => _showSteps = true);
                    }
                  : null,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start Guided Steps'),
            ),
            if (!_canStart)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Complete all tool, prerequisite, and safety checks (including critical warning acknowledgement) before starting.',
                  style: TextStyle(color: AppTheme.dangerRed, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
          ] else ...[
            _stepsCard(context),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoScreen(guide: g, captionsEnabled: app.captionsEnabled))),
                  icon: const Icon(Icons.play_circle_outline),
                  label: const Text('Video Guide'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: g.supportsArDemo
                      ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArDemoScreen(guide: g)))
                      : null,
                  icon: const Icon(Icons.view_in_ar_outlined),
                  label: const Text('AR Demo'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MaintenanceHistoryScreen(appState: app, prefillGuideId: g.id))),
            icon: const Icon(Icons.add_task),
            label: const Text('Log this maintenance'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(g.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _chip(Icons.signal_cellular_alt, g.difficultyLabel),
            if (g.estimatedTime != null) _chip(Icons.schedule, g.estimatedTime!),
            _chip(Icons.verified_user_outlined, g.verificationLabel),
          ],
        ),
      ],
    );
  }

  Widget _demoBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cautionYellow.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cautionYellow),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppTheme.cautionYellow),
          const SizedBox(width: 10),
          Expanded(child: Text(g.demoLabel.isNotEmpty ? g.demoLabel : 'Educational content. Verify with your owner manual.', style: const TextStyle(fontSize: 13, height: 1.4))),
        ],
      ),
    );
  }

  Widget _compatCard(CompatibilityInfo compat, String? vehicleName) {
    final isUnknown = compat.status == 'unknown';
    final color = isUnknown ? AppTheme.cautionYellow : AppTheme.successGreen;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: color)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(isUnknown ? Icons.help_outline : Icons.check_circle_outline, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isUnknown ? 'Compatibility: Verify for your vehicle' : 'Compatibility note',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(compat.note, style: const TextStyle(fontSize: 13, height: 1.4)),
                  if (vehicleName != null) ...[
                    const SizedBox(height: 4),
                    Text('Active vehicle: $vehicleName', style: const TextStyle(fontSize: 12, color: AppTheme.midGrey)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard(BuildContext context, {required IconData icon, required String title, required Widget child, Color? iconColor}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: iconColor ?? AppTheme.electricBlue, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
            ]),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }

  Widget _stepsCard(BuildContext context) {
    final total = g.steps.length;
    final step = g.steps[_stepIndex];
    final completed = app.completedStepsFor(g.id);
    final isDone = completed.contains(_stepIndex);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppTheme.electricBlue)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.directions_walk, color: AppTheme.electricBlue),
                const SizedBox(width: 8),
                Text('Step ${_stepIndex + 1} of $total', style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('${(((_stepIndex + 1) / total) * 100).round()}%', style: const TextStyle(color: AppTheme.midGrey)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: (_stepIndex + 1) / total, minHeight: 8, borderRadius: BorderRadius.circular(4)),
            const SizedBox(height: 16),
            Text(step.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(step.instruction, style: const TextStyle(height: 1.5)),
            if (step.caution != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.dangerRed.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.dangerRed.withValues(alpha: 0.4)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppTheme.dangerRed, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(step.caution!, style: const TextStyle(color: AppTheme.dangerRed, fontSize: 13))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            CheckboxListTile(
              value: isDone,
              onChanged: (_) => setState(() => app.toggleStepCompleted(g.id, _stepIndex)),
              title: const Text('I completed this step safely'),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            // Keep stop conditions visible
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
              child: const Row(
                children: [
                  Icon(Icons.pan_tool_outlined, size: 18, color: AppTheme.midGrey),
                  SizedBox(width: 8),
                  Expanded(child: Text('Stop if unsure, if something doesn\'t fit, or if you see damage/leaks. Seek professional help.', style: TextStyle(fontSize: 12))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                OutlinedButton(
                  onPressed: _stepIndex > 0
                      ? () {
                          setState(() => _stepIndex--);
                          app.setProgress(g.id, _stepIndex);
                        }
                      : null,
                  child: const Text('Back'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    app.clearSafetyAck(g.id);
                    setState(() => _showSteps = false);
                  },
                  child: const Text('Stop guide'),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _stepIndex < total - 1
                      ? () {
                          setState(() => _stepIndex++);
                          app.setProgress(g.id, _stepIndex);
                        }
                      : () {
                          app.setProgress(g.id, _stepIndex);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Guide completed. Log it in Maintenance History if you performed real work (with a professional if needed).')));
                        },
                  child: Text(_stepIndex < total - 1 ? 'Next' : 'Finish'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: AppTheme.electricBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: AppTheme.electricBlue),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.electricBlue)),
      ]),
    );
  }
}
