import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../models/vehicle.dart';
import '../app/theme.dart';

class VehicleScreen extends StatefulWidget {
  final AppState appState;
  const VehicleScreen({super.key, required this.appState});

  @override
  State<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends State<VehicleScreen> {
  @override
  Widget build(BuildContext context) {
    final vehicles = widget.appState.vehicles;
    final activeId = widget.appState.activeVehicleId;
    return Scaffold(
      appBar: AppBar(title: const Text('My Vehicles')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add vehicle'),
      ),
      body: vehicles.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.garage_outlined, size: 72, color: AppTheme.midGrey),
                    const SizedBox(height: 16),
                    const Text('No vehicles yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Add your vehicle to get compatibility notes on guides.', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(onPressed: () => _showForm(context), icon: const Icon(Icons.add), label: const Text('Add vehicle')),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: vehicles.length,
              itemBuilder: (context, i) {
                final v = vehicles[i];
                final isActive = v.id == activeId;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: isActive ? AppTheme.electricBlue : Colors.transparent, width: 1.5),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.electricBlue.withValues(alpha: 0.1),
                      child: const Icon(Icons.directions_car, color: AppTheme.electricBlue),
                    ),
                    title: Row(
                      children: [
                        Expanded(child: Text(v.displayName, style: const TextStyle(fontWeight: FontWeight.bold))),
                        if (isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: AppTheme.electricBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                            child: const Text('Active', style: TextStyle(fontSize: 11, color: AppTheme.electricBlue, fontWeight: FontWeight.w600)),
                          ),
                      ],
                    ),
                    subtitle: Text('${v.fuelType} • ${v.engineOrPowertrain}\nOdometer: ${v.odometerKm} km'),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (val) async {
                        if (val == 'select') {
                          await widget.appState.setActiveVehicle(v.id);
                          setState(() {});
                        } else if (val == 'edit') {
                          _showForm(context, existing: v);
                        } else if (val == 'delete') {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete vehicle?'),
                              content: Text('Remove ${v.displayName}? Maintenance history will be kept.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await widget.appState.deleteVehicle(v.id);
                            setState(() {});
                          }
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'select', child: Text('Set as active')),
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                    onTap: () async {
                      await widget.appState.setActiveVehicle(v.id);
                      setState(() {});
                    },
                  ),
                );
              },
            ),
    );
  }

  void _showForm(BuildContext context, {Vehicle? existing}) {
    final makeCtrl = TextEditingController(text: existing?.manufacturer ?? '');
    final modelCtrl = TextEditingController(text: existing?.model ?? '');
    final yearCtrl = TextEditingController(text: existing?.year.toString() ?? '');
    final engineCtrl = TextEditingController(text: existing?.engineOrPowertrain ?? '');
    final fuelCtrl = TextEditingController(text: existing?.fuelType ?? '');
    final odoCtrl = TextEditingController(text: existing?.odometerKm.toString() ?? '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(existing == null ? 'Add Vehicle' : 'Edit Vehicle', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(controller: makeCtrl, decoration: const InputDecoration(labelText: 'Manufacturer (e.g. Toyota)'), validator: _req),
                const SizedBox(height: 10),
                TextFormField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'Model (e.g. Corolla)'), validator: _req),
                const SizedBox(height: 10),
                TextFormField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'Year (e.g. 2020)'), keyboardType: TextInputType.number, validator: _yearValidator),
                const SizedBox(height: 10),
                TextFormField(controller: engineCtrl, decoration: const InputDecoration(labelText: 'Engine / Powertrain (e.g. 1.8L Petrol, Hybrid)'), validator: _req),
                const SizedBox(height: 10),
                TextFormField(controller: fuelCtrl, decoration: const InputDecoration(labelText: 'Fuel type (Petrol/Diesel/Hybrid/EV)'), validator: _req),
                const SizedBox(height: 10),
                TextFormField(controller: odoCtrl, decoration: const InputDecoration(labelText: 'Odometer (km)'), keyboardType: TextInputType.number, validator: _odoValidator),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final year = int.parse(yearCtrl.text.trim());
                      final odo = int.parse(odoCtrl.text.trim());
                      if (existing == null) {
                        await widget.appState.addVehicle(
                          manufacturer: makeCtrl.text.trim(),
                          model: modelCtrl.text.trim(),
                          year: year,
                          engineOrPowertrain: engineCtrl.text.trim(),
                          fuelType: fuelCtrl.text.trim(),
                          odometerKm: odo,
                        );
                      } else {
                        await widget.appState.updateVehicle(existing.copyWith(
                          manufacturer: makeCtrl.text.trim(),
                          model: modelCtrl.text.trim(),
                          year: year,
                          engineOrPowertrain: engineCtrl.text.trim(),
                          fuelType: fuelCtrl.text.trim(),
                          odometerKm: odo,
                        ));
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                      setState(() {});
                    },
                    child: Text(existing == null ? 'Save vehicle' : 'Update vehicle'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;
  String? _yearValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = int.tryParse(v.trim());
    if (n == null || n < 1950 || n > DateTime.now().year + 1) return 'Enter a valid year';
    return null;
  }
  String? _odoValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = int.tryParse(v.trim());
    if (n == null || n < 0 || n > 2000000) return 'Enter a valid odometer reading';
    return null;
  }
}
