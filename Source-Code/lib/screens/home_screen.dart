import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../data/guide_repository.dart';
import '../app/theme.dart';
import '../widgets/guide_card.dart';
import 'guide_detail_screen.dart';
import 'vehicle_screen.dart';
import 'maintenance_history_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState appState;
  final VoidCallback onOpenGuides;
  const HomeScreen({super.key, required this.appState, required this.onOpenGuides});

  @override
  Widget build(BuildContext context) {
    final vehicle = appState.activeVehicle;
    final guides = GuideRepository.guides;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CarCareDIY', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Understand Your Car. Maintain It Smarter.',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Maintenance history',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MaintenanceHistoryScreen(appState: appState)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _greeting(context, vehicle?.manufacturer),
          const SizedBox(height: 16),
          _vehicleCard(context, vehicle),
          const SizedBox(height: 16),
          _sectionTitle(context, 'Safety Alerts', icon: Icons.warning_amber_rounded, iconColor: AppTheme.cautionYellow),
          const SizedBox(height: 8),
          _safetyAlert(context),
          const SizedBox(height: 16),
          _sectionTitle(context, 'Maintenance Overview', icon: Icons.build_circle_outlined),
          const SizedBox(height: 8),
          _overviewRow(context),
          const SizedBox(height: 16),
          _sectionTitle(context, 'Upcoming Reminders', icon: Icons.notifications_active_outlined),
          const SizedBox(height: 8),
          _remindersCard(context),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionTitle(context, 'Quick Guides', icon: Icons.menu_book_outlined),
              TextButton(onPressed: onOpenGuides, child: const Text('See all')),
            ],
          ),
          const SizedBox(height: 8),
          ...guides.map((g) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GuideCard(
                  guide: g,
                  vehicle: vehicle,
                  isBookmarked: appState.isBookmarked(g.id),
                  onBookmark: () => appState.toggleBookmark(g.id),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GuideDetailScreen(appState: appState, guide: g),
                    ),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _greeting(BuildContext context, String? name) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.navy, Color(0xFF1A3A5C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.electricBlue,
            child: Icon(Icons.directions_car, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, Driver 👋',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Learn safe, vehicle-aware car care basics.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vehicleCard(BuildContext context, vehicle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.electricBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.garage_outlined, color: AppTheme.electricBlue),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('My Vehicle', style: Theme.of(context).textTheme.labelMedium),
                  const SizedBox(height: 2),
                  Text(
                    vehicle?.displayName ?? 'No vehicle selected',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    vehicle != null
                        ? '${vehicle.fuelType} • ${vehicle.engineOrPowertrain}'
                        : 'Add a vehicle for tailored compatibility notes',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => VehicleScreen(appState: appState)),
              ),
              child: Text(vehicle == null ? 'Add' : 'Manage'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _safetyAlert(BuildContext context) {
    return Card(
      color: AppTheme.cautionYellow.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.cautionYellow),
      ),
      child: const Padding(
        padding: EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.health_and_safety, color: AppTheme.cautionYellow),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Safety first: These guides are educational. Always confirm steps and specs in your owner manual. Never open a hot cooling system, and do not attempt jump-starting from this app.',
                style: TextStyle(fontSize: 13, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewRow(BuildContext context) {
    final items = [
      _OverviewItem('Wipers', Icons.wb_auto_outlined, AppTheme.electricBlue, 'Check condition'),
      _OverviewItem('Coolant', Icons.thermostat_outlined, Colors.teal, 'Check level (cold)'),
      _OverviewItem('Bulbs', Icons.lightbulb_outline, AppTheme.cautionYellow, 'Inspect lights'),
      _OverviewItem('Battery', Icons.battery_charging_full_outlined, Colors.green, 'Watch for signs'),
    ];
    return Row(
      children: items
          .map((i) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                      child: Column(
                        children: [
                          Icon(i.icon, color: i.color, size: 28),
                          const SizedBox(height: 8),
                          Text(i.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                          const SizedBox(height: 2),
                          Text(i.note, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppTheme.midGrey)),
                        ],
                      ),
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _remindersCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _reminderRow(Icons.visibility_outlined, 'Inspect wiper blades', 'Every 6-12 months or when streaking'),
            const Divider(height: 16),
            _reminderRow(Icons.thermostat_outlined, 'Check coolant level (engine cold)', 'Monthly / before long trips'),
            const Divider(height: 16),
            _reminderRow(Icons.lightbulb_outline, 'Test all exterior lights', 'Monthly'),
            const Divider(height: 16),
            _reminderRow(Icons.battery_alert_outlined, 'Watch for battery warning signs', 'Before seasonal changes'),
          ],
        ),
      ),
    );
  }

  Widget _reminderRow(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.electricBlue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.midGrey)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String title, {IconData? icon, Color? iconColor}) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: iconColor ?? AppTheme.electricBlue),
          const SizedBox(width: 8),
        ],
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _OverviewItem {
  final String label;
  final IconData icon;
  final Color color;
  final String note;
  _OverviewItem(this.label, this.icon, this.color, this.note);
}
