import 'package:flutter_test/flutter_test.dart';
import 'package:car_care_diy/models/vehicle.dart';
import 'package:car_care_diy/models/guide.dart';
import 'package:car_care_diy/models/maintenance_record.dart';
import 'package:car_care_diy/data/guide_repository.dart';

void main() {
  group('GuideRepository', () {
    test('contains 4 core guides', () {
      expect(GuideRepository.guides.length, 4);
    });

    test('finds guide by id', () {
      final g = GuideRepository.byId('wiper_blades');
      expect(g, isNotNull);
      expect(g!.category, GuideCategory.wiperBlades);
    });

    test('unknown id returns null', () {
      expect(GuideRepository.byId('nope'), isNull);
    });
  });

  group('Vehicle', () {
    test('serializes and deserializes', () {
      final v = Vehicle(
        id: '1',
        manufacturer: 'Toyota',
        model: 'Corolla',
        year: 2020,
        engineOrPowertrain: '1.8L',
        fuelType: 'Petrol',
        odometerKm: 50000,
      );
      final json = v.toJson();
      final restored = Vehicle.fromJson(json);
      expect(restored.displayName, '2020 Toyota Corolla');
      expect(restored.odometerKm, 50000);
    });
  });

  group('MaintenanceRecord', () {
    test('calculates estimated savings from user-entered costs', () {
      final r = MaintenanceRecord(
        id: 'r1',
        vehicleId: 'v1',
        guideId: 'wiper_blades',
        title: 'Wipers',
        completedDate: DateTime(2026, 1, 1),
        notes: '',
        userCost: 30,
        shopQuote: 80,
      );
      expect(r.estimatedSavings, 50);
    });

    test('returns null savings when costs missing', () {
      final r = MaintenanceRecord(
        id: 'r2',
        vehicleId: 'v1',
        guideId: 'wiper_blades',
        title: 'Wipers',
        completedDate: DateTime(2026, 1, 1),
        notes: '',
      );
      expect(r.estimatedSavings, isNull);
    });
  });

  group('Guide compatibility', () {
    test('returns unknown when no vehicle', () {
      final g = GuideRepository.guides.first;
      final c = g.compatibilityFor(null);
      expect(c.status, 'unknown');
    });

    test('returns vehicle-aware note when vehicle selected', () {
      final g = GuideRepository.guides.first;
      final c = g.compatibilityFor('Toyota');
      expect(c.note, contains('Toyota'));
      expect(c.status, 'unknown'); // still requires manual verification
    });
  });

  group('Guide content safety', () {
    test('all guides have critical warnings', () {
      for (final g in GuideRepository.guides) {
        expect(g.criticalWarnings, isNotEmpty, reason: g.id);
        expect(g.safetyChecklist, isNotEmpty, reason: g.id);
        expect(g.sources, isNotEmpty, reason: g.id);
      }
    });

    test('all guides are marked demo/educational or verified', () {
      for (final g in GuideRepository.guides) {
        expect(g.verificationStatus, isNotNull);
      }
    });

    test('battery guide does not contain jump-start procedure steps', () {
      final battery = GuideRepository.byId('battery_awareness')!;
      final allText = battery.steps.map((s) => '${s.title} ${s.instruction} ${s.caution ?? ''}').join(' ').toLowerCase();
      expect(allText.contains('connect red cable'), false);
      expect(allText.contains('connect black cable'), false);
      // it should warn about jump starting
      final warnings = battery.criticalWarnings.join(' ').toLowerCase();
      expect(warnings.contains('jump-start'), true);
    });
  });
}
