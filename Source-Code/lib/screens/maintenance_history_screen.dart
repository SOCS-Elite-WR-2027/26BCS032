import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../models/maintenance_record.dart';
import '../data/guide_repository.dart';
import '../app/theme.dart';

class MaintenanceHistoryScreen extends StatefulWidget {
  final AppState appState;
  final String? prefillGuideId;
  const MaintenanceHistoryScreen({super.key, required this.appState, this.prefillGuideId});

  @override
  State<MaintenanceHistoryScreen> createState() => _MaintenanceHistoryScreenState();
}

class _MaintenanceHistoryScreenState extends State<MaintenanceHistoryScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.prefillGuideId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showForm(context, prefillGuideId: widget.prefillGuideId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final records = widget.appState.history;
    return Scaffold(
      appBar: AppBar(title: const Text('Maintenance History')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add record'),
      ),
      body: records.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.history, size: 72, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No maintenance records', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('Log completed maintenance to track what you\'ve done.', textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              itemBuilder: (context, i) => _recordCard(records[i]),
            ),
    );
  }

  Widget _recordCard(MaintenanceRecord r) {
    final vehicle = widget.appState.vehicles.where((v) => v.id == r.vehicleId).toList();
    final vehicleName = vehicle.isNotEmpty ? vehicle.first.displayName : 'Unknown vehicle';
    final dateStr = DateFormat('dd MMM yyyy').format(r.completedDate);
    final savings = r.estimatedSavings;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.build_circle_outlined, color: AppTheme.electricBlue),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('$vehicleName • $dateStr', style: const TextStyle(fontSize: 12, color: AppTheme.midGrey)),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'edit') _showForm(context, existing: r);
                    if (v == 'delete') {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete record?'),
                          content: const Text('This maintenance record will be removed.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                          ],
                        ),
                      );
                      if (ok == true) {
                        await widget.appState.deleteHistory(r.id);
                        setState(() {});
                      }
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            if (r.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(r.notes, style: const TextStyle(height: 1.4)),
            ],
            if (savings != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                child: Text(
                  'Estimated savings: \$${savings.toStringAsFixed(2)} (estimate only, based on your entered costs).',
                  style: const TextStyle(fontSize: 12, color: Colors.green),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showForm(BuildContext context, {MaintenanceRecord? existing, String? prefillGuideId}) {
    final guides = GuideRepository.guides;
    String guideId = existing?.guideId ?? prefillGuideId ?? guides.first.id;
    String vehicleId = existing?.vehicleId ?? (widget.appState.activeVehicleId ?? '');
    final titleCtrl = TextEditingController(text: existing?.title ?? (GuideRepository.byId(guideId)?.title ?? ''));
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    final costCtrl = TextEditingController(text: existing?.userCost?.toString() ?? '');
    final quoteCtrl = TextEditingController(text: existing?.shopQuote?.toString() ?? '');
    DateTime date = existing?.completedDate ?? DateTime.now();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(existing == null ? 'Add Maintenance Record' : 'Edit Record', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: guideId,
                    decoration: const InputDecoration(labelText: 'Guide / category'),
                    items: guides.map((g) => DropdownMenuItem(value: g.id, child: Text(g.title))).toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setModalState(() {
                        guideId = v;
                        if (titleCtrl.text.isEmpty || guides.any((g) => g.title == titleCtrl.text)) {
                          titleCtrl.text = GuideRepository.byId(v)?.title ?? '';
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: widget.appState.vehicles.any((v) => v.id == vehicleId) ? vehicleId : null,
                    decoration: const InputDecoration(labelText: 'Vehicle'),
                    items: widget.appState.vehicles.map((v) => DropdownMenuItem(value: v.id, child: Text(v.displayName))).toList(),
                    onChanged: (v) => setModalState(() => vehicleId = v ?? ''),
                    validator: (v) => (v == null || v.isEmpty) ? 'Select a vehicle (add one in My Vehicles first)' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Completion date'),
                    subtitle: Text(DateFormat('dd MMM yyyy').format(date)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setModalState(() => date = picked);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 3),
                  const SizedBox(height: 10),
                  TextFormField(controller: costCtrl, decoration: const InputDecoration(labelText: 'Your cost (optional)'), keyboardType: TextInputType.number),
                  const SizedBox(height: 10),
                  TextFormField(controller: quoteCtrl, decoration: const InputDecoration(labelText: 'Shop quote (optional, for estimate)'), keyboardType: TextInputType.number),
                  const SizedBox(height: 6),
                  const Text('Estimated savings are calculated only from values you enter and are shown as estimates.', style: TextStyle(fontSize: 12, color: AppTheme.midGrey)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        double? parseNum(String s) => s.trim().isEmpty ? null : double.tryParse(s.trim());
                        final userCost = parseNum(costCtrl.text);
                        final shopQuote = parseNum(quoteCtrl.text);
                        if (existing == null) {
                          await widget.appState.addHistory(
                            vehicleId: vehicleId,
                            guideId: guideId,
                            title: titleCtrl.text.trim(),
                            completedDate: date,
                            notes: notesCtrl.text.trim(),
                            userCost: userCost,
                            shopQuote: shopQuote,
                          );
                        } else {
                          await widget.appState.updateHistory(MaintenanceRecord(
                            id: existing.id,
                            vehicleId: vehicleId,
                            guideId: guideId,
                            title: titleCtrl.text.trim(),
                            completedDate: date,
                            notes: notesCtrl.text.trim(),
                            userCost: userCost,
                            shopQuote: shopQuote,
                          ));
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                        setState(() {});
                      },
                      child: Text(existing == null ? 'Save record' : 'Update record'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
