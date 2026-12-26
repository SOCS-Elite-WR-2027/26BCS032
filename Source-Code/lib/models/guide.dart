enum GuideCategory { wiperBlades, coolant, bulbs, battery }

enum VerificationStatus { verified, demoOnly, unknownCompatibility }

enum Difficulty { easy, moderate, advanced }

class GuideTool {
  final String name;
  final bool isProtective;

  const GuideTool(this.name, {this.isProtective = false});
}

class GuideStep {
  final String title;
  final String instruction;
  final String? caution;
  final String? imageAsset; // placeholder key

  const GuideStep({
    required this.title,
    required this.instruction,
    this.caution,
    this.imageAsset,
  });
}

class SourceReference {
  final String name;
  final String applicableTo;
  final String revisionDate;
  final String urlNote;

  const SourceReference({
    required this.name,
    required this.applicableTo,
    required this.revisionDate,
    this.urlNote = '',
  });
}

class CompatibilityInfo {
  final String status; // 'compatible', 'unknown', 'not_supported'
  final String note;

  const CompatibilityInfo({required this.status, required this.note});
}

class MaintenanceGuide {
  final String id;
  final GuideCategory category;
  final String title;
  final String shortDescription;
  final String overview;
  final Difficulty difficulty;
  final String? estimatedTime; // null when not supported
  final List<GuideTool> tools;
  final List<String> prerequisites;
  final List<String> safetyChecklist;
  final List<String> criticalWarnings;
  final List<GuideStep> steps;
  final List<SourceReference> sources;
  final VerificationStatus verificationStatus;
  final String demoLabel;
  final bool supportsArDemo;
  final String professionalHelpNote;

  const MaintenanceGuide({
    required this.id,
    required this.category,
    required this.title,
    required this.shortDescription,
    required this.overview,
    required this.difficulty,
    this.estimatedTime,
    required this.tools,
    required this.prerequisites,
    required this.safetyChecklist,
    required this.criticalWarnings,
    required this.steps,
    required this.sources,
    required this.verificationStatus,
    this.demoLabel = '',
    this.supportsArDemo = false,
    required this.professionalHelpNote,
  });

  String get categoryLabel {
    switch (category) {
      case GuideCategory.wiperBlades:
        return 'Wiper Blades';
      case GuideCategory.coolant:
        return 'Coolant';
      case GuideCategory.bulbs:
        return 'Vehicle Bulbs';
      case GuideCategory.battery:
        return 'Battery Awareness';
    }
  }

  String get difficultyLabel {
    switch (difficulty) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.moderate:
        return 'Moderate';
      case Difficulty.advanced:
        return 'Advanced';
    }
  }

  String get verificationLabel {
    switch (verificationStatus) {
      case VerificationStatus.verified:
        return 'Verified educational content';
      case VerificationStatus.demoOnly:
        return 'Demo / educational only';
      case VerificationStatus.unknownCompatibility:
        return 'Compatibility unknown';
    }
  }

  CompatibilityInfo compatibilityFor(String? manufacturer) {
    // Conservative: we only claim "general educational" compatibility.
    // Vehicle-specific fitment is always "verify in owner manual".
    if (manufacturer == null || manufacturer.trim().isEmpty) {
      return const CompatibilityInfo(
        status: 'unknown',
        note: 'Select a vehicle to see compatibility notes. Always confirm with your owner manual.',
      );
    }
    return CompatibilityInfo(
      status: 'unknown',
      note:
          'General educational guide for $manufacturer vehicles. Exact parts, procedures, and specifications vary by model/year. Confirm with your owner manual or dealer before taking action.',
    );
  }
}
