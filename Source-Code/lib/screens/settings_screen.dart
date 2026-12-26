import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../app/theme.dart';
import 'vehicle_screen.dart';
import 'maintenance_history_screen.dart';

class SettingsScreen extends StatelessWidget {
  final AppState appState;
  const SettingsScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          _section('Appearance'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            subtitle: const Text('Use dark theme for low-light comfort'),
            value: appState.themeMode == ThemeMode.dark,
            onChanged: (v) => appState.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
          ),
          RadioGroup<ThemeMode>(
            groupValue: appState.themeMode,
            onChanged: (v) {
              if (v != null) appState.setThemeMode(v);
            },
            child: const Column(
              children: [
                RadioListTile<ThemeMode>(
                  secondary: Icon(Icons.brightness_auto),
                  title: Text('Use system theme'),
                  value: ThemeMode.system,
                ),
              ],
            ),
          ),
          const Divider(),
          _section('Accessibility'),
          ListTile(
            leading: const Icon(Icons.text_fields),
            title: const Text('Text size'),
            subtitle: Text('Current: ${(appState.textScale * 100).round()}%'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('A', style: TextStyle(fontSize: 12)),
                Expanded(
                  child: Slider(
                    value: appState.textScale,
                    min: 0.9,
                    max: 1.4,
                    divisions: 5,
                    label: '${(appState.textScale * 100).round()}%',
                    onChanged: (v) => appState.setTextScale(v),
                  ),
                ),
                const Text('A', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.closed_caption_outlined),
            title: const Text('Video captions (when available)'),
            subtitle: const Text('Show captions in video guide resources'),
            value: appState.captionsEnabled,
            onChanged: (v) => appState.setCaptionsEnabled(v),
          ),
          const Divider(),
          _section('My Data'),
          ListTile(
            leading: const Icon(Icons.garage_outlined),
            title: const Text('Manage vehicles'),
            subtitle: Text(appState.activeVehicle?.displayName ?? 'No vehicle selected'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VehicleScreen(appState: appState))),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Maintenance history'),
            subtitle: Text('${appState.history.length} record(s)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MaintenanceHistoryScreen(appState: appState))),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppTheme.dangerRed),
            title: const Text('Clear all local data', style: TextStyle(color: AppTheme.dangerRed)),
            subtitle: const Text('Removes vehicles, saved guides, progress, and history'),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Clear all data?'),
                  content: const Text('This will remove all vehicles, saved guides, progress, and maintenance history from this device. This cannot be undone.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear', style: TextStyle(color: AppTheme.dangerRed))),
                  ],
                ),
              );
              if (confirm == true) {
                await appState.clearAllData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All local data cleared.')));
                }
              }
            },
          ),
          const Divider(),
          _section('Privacy & About'),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy information'),
            onTap: () => _showPrivacy(context),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About CarCareDIY'),
            onTap: () => _showAbout(context),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.electricBlue)),
    );
  }

  void _showPrivacy(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Privacy Information'),
        content: const SingleChildScrollView(
          child: Text(
            'CarCareDIY is designed with privacy in mind.\n\n'
            '• Local storage only: Your vehicles, saved guides, progress, and maintenance history are stored locally on your device.\n\n'
            '• No account required: The app does not require sign-up or login.\n\n'
            '• No tracking: The app does not include advertising trackers.\n\n'
            '• Camera permission: Requested only when you open the AR Demo feature. Camera frames are not recorded or uploaded by default.\n\n'
            '• No cloud uploads: Your data is not uploaded to our servers.\n\n'
            '• Clear data: You can delete all local data at any time from Settings.\n\n'
            'Note: If you open external links (e.g., manufacturer manuals), those websites have their own privacy policies.',
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'CarCareDIY',
      applicationVersion: '1.0.0',
      applicationIcon: const CircleAvatar(
        backgroundColor: AppTheme.electricBlue,
        child: Icon(Icons.directions_car, color: Colors.white),
      ),
      children: const [
        SizedBox(height: 12),
        Text('Understand Your Car. Maintain It Smarter.'),
        SizedBox(height: 8),
        Text('An educational car maintenance app with vehicle-aware guides, safety checklists, and learning resources. '
            'Always follow your owner manual and seek professional help when needed.'),
      ],
    );
  }
}
