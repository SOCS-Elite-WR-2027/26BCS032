import 'package:flutter/material.dart';
import '../models/guide.dart';
import '../models/vehicle.dart';
import '../app/theme.dart';

class GuideCard extends StatelessWidget {
  final MaintenanceGuide guide;
  final Vehicle? vehicle;
  final bool isBookmarked;
  final VoidCallback onBookmark;
  final VoidCallback onTap;

  const GuideCard({
    super.key,
    required this.guide,
    required this.vehicle,
    required this.isBookmarked,
    required this.onBookmark,
    required this.onTap,
  });

  IconData get _icon {
    switch (guide.category) {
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

  Color get _color {
    switch (guide.category) {
      case GuideCategory.wiperBlades:
        return AppTheme.electricBlue;
      case GuideCategory.coolant:
        return Colors.teal;
      case GuideCategory.bulbs:
        return AppTheme.cautionYellow;
      case GuideCategory.battery:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final compat = guide.compatibilityFor(vehicle?.manufacturer);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_icon, color: _color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(guide.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 2),
                        Text(guide.shortDescription,
                            style: const TextStyle(fontSize: 12, color: AppTheme.midGrey)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isBookmarked ? 'Remove bookmark' : 'Save guide',
                    onPressed: onBookmark,
                    icon: Icon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: isBookmarked ? AppTheme.electricBlue : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _pill(Icons.signal_cellular_alt, guide.difficultyLabel),
                  if (guide.estimatedTime != null)
                    _pill(Icons.schedule, guide.estimatedTime!),
                  _pill(Icons.build_outlined, '${guide.tools.length} tools'),
                  _pill(
                    Icons.verified_outlined,
                    guide.verificationStatus == VerificationStatus.demoOnly ? 'Demo/educational' : 'Verified',
                    color: guide.verificationStatus == VerificationStatus.demoOnly
                        ? AppTheme.cautionYellow
                        : AppTheme.successGreen,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    compat.status == 'unknown' ? Icons.help_outline : Icons.check_circle_outline,
                    size: 16,
                    color: compat.status == 'unknown' ? AppTheme.cautionYellow : AppTheme.successGreen,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      compat.status == 'unknown' ? 'Compatibility: check owner manual' : 'Compatible (see notes)',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.midGrey),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(IconData icon, String label, {Color? color}) {
    final c = color ?? AppTheme.midGrey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
