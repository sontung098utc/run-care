import 'package:flutter_test/flutter_test.dart';
import 'package:runcare_app/core/biometrics/biometrics_calculator.dart';
import 'package:runcare_app/features/wearables/aolon_tetra4_service.dart';

void main() {
  group('BiometricsCalculator', () {
    test('calculates BMI, BMR, Tanaka HRmax and Karvonen 5 HR Zones', () {
      final summary = BiometricsCalculator.evaluate(
        weightKg: 70,
        heightCm: 175,
        age: 30,
        sex: BiologicalSex.male,
        hrRest: 60,
      );

      expect(summary.bmi, 22.9);
      expect(summary.bmiCategoryEn, 'Normal');
      expect(summary.bmrKcal, 1649);
      expect(summary.hrMaxTanaka, 187); // round(208 - 21) = 187
      expect(summary.zones.length, 5);
      expect(summary.zones[1].zone, 2); // Aerobic Base Zone 2
      expect(summary.zones[1].minBpm, 136); // 60 + 0.6*(127) = 136.2
      expect(summary.zones[1].maxBpm, 149); // 60 + 0.7*(127) = 148.9
    });
  });

  group('AolonTetra4Service BLE Heart Rate Parser (0x2A37)', () {
    test('parses 8-bit BLE heart rate packet', () {
      // Flags = 0x00 (8-bit HR), HR = 142 bpm
      expect(AolonTetra4Service.parseBleHeartRateMeasurement([0x00, 142]), 142);
    });

    test('parses 16-bit BLE heart rate packet', () {
      // Flags = 0x01 (16-bit HR), HR = 165 bpm (0xA5, 0x00)
      expect(
        AolonTetra4Service.parseBleHeartRateMeasurement([0x01, 0xA5, 0x00]),
        165,
      );
    });

    test('returns null on malformed packet', () {
      expect(AolonTetra4Service.parseBleHeartRateMeasurement([0x00]), isNull);
    });
  });
}
