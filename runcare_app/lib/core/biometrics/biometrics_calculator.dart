enum BiologicalSex { male, female }

class HeartRateZone {
  final int zone;
  final String nameVi;
  final String nameEn;
  final int minBpm;
  final int maxBpm;

  const HeartRateZone({
    required this.zone,
    required this.nameVi,
    required this.nameEn,
    required this.minBpm,
    required this.maxBpm,
  });
}

class BiometricSummary {
  final double bmi;
  final String bmiCategoryVi;
  final String bmiCategoryEn;
  final double bmrKcal;
  final int hrMaxTanaka;
  final List<HeartRateZone> zones;

  const BiometricSummary({
    required this.bmi,
    required this.bmiCategoryVi,
    required this.bmiCategoryEn,
    required this.bmrKcal,
    required this.hrMaxTanaka,
    required this.zones,
  });
}

/// Evidence-based runner biometrics calculator:
/// - BMI: WHO standard (kg / m^2)
/// - BMR: Mifflin-St Jeor equation
/// - HRmax: Tanaka et al. (2001) = 208 - 0.7 * age
/// - HR Zones: Karvonen Heart Rate Reserve (HRR) method
class BiometricsCalculator {
  static double calculateBmi({
    required double weightKg,
    required double heightCm,
  }) {
    final heightM = heightCm / 100.0;
    return double.parse((weightKg / (heightM * heightM)).toStringAsFixed(1));
  }

  static double calculateBmr({
    required double weightKg,
    required double heightCm,
    required int age,
    required BiologicalSex sex,
  }) {
    final base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    final result = sex == BiologicalSex.male ? base + 5 : base - 161;
    return double.parse(result.toStringAsFixed(0));
  }

  static int calculateHrMaxTanaka(int age) {
    return (208 - (0.7 * age)).round();
  }

  static List<HeartRateZone> calculateKarvonenZones({
    required int hrMax,
    required int hrRest,
  }) {
    final hrr = (hrMax - hrRest).clamp(30, 180);
    int bpmAt(double pct) => (hrRest + (hrr * pct)).round();

    return [
      HeartRateZone(
        zone: 1,
        nameVi: 'Hồi phục (Recovery)',
        nameEn: 'Recovery',
        minBpm: bpmAt(0.50),
        maxBpm: bpmAt(0.60),
      ),
      HeartRateZone(
        zone: 2,
        nameVi: 'Nền tảng hiếu khí (Aerobic)',
        nameEn: 'Aerobic Base',
        minBpm: bpmAt(0.60),
        maxBpm: bpmAt(0.70),
      ),
      HeartRateZone(
        zone: 3,
        nameVi: 'Nhịp độ (Tempo)',
        nameEn: 'Tempo',
        minBpm: bpmAt(0.70),
        maxBpm: bpmAt(0.80),
      ),
      HeartRateZone(
        zone: 4,
        nameVi: 'Ngưỡng Lactate (Threshold)',
        nameEn: 'Lactate Threshold',
        minBpm: bpmAt(0.80),
        maxBpm: bpmAt(0.90),
      ),
      HeartRateZone(
        zone: 5,
        nameVi: 'Tối đa (VO2 Max)',
        nameEn: 'VO2 Max',
        minBpm: bpmAt(0.90),
        maxBpm: hrMax,
      ),
    ];
  }

  static BiometricSummary evaluate({
    required double weightKg,
    required double heightCm,
    required int age,
    required BiologicalSex sex,
    int hrRest = 62,
  }) {
    final bmi = calculateBmi(weightKg: weightKg, heightCm: heightCm);
    final (catVi, catEn) = switch (bmi) {
      < 18.5 => ('Thiếu cân', 'Underweight'),
      < 25.0 => ('Bình thường', 'Normal'),
      < 30.0 => ('Thừa cân', 'Overweight'),
      _ => ('Béo phì', 'Obese'),
    };
    final bmr = calculateBmr(
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      sex: sex,
    );
    final hrMax = calculateHrMaxTanaka(age);
    final zones = calculateKarvonenZones(hrMax: hrMax, hrRest: hrRest);

    return BiometricSummary(
      bmi: bmi,
      bmiCategoryVi: catVi,
      bmiCategoryEn: catEn,
      bmrKcal: bmr,
      hrMaxTanaka: hrMax,
      zones: zones,
    );
  }
}
