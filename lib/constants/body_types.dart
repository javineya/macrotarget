import 'dart:math';

enum BiologicalSex { male, female, other }

enum WeightUnit { kg, lb }

enum LengthUnit { cm, inch }

enum AxisBand { low, medium, high }

enum BodyType9 {
  lowFatLowMuscle,
  lowFatMediumMuscle,
  lowFatHighMuscle,
  mediumFatLowMuscle,
  mediumFatMediumMuscle,
  mediumFatHighMuscle,
  highFatLowMuscle,
  highFatMediumMuscle,
  highFatHighMuscle,
}

class AxisThresholds {
  const AxisThresholds({
    required this.lowMax,
    required this.mediumMax,
  });

  final double lowMax;
  final double mediumMax;

  AxisBand bandFor(double value) {
    if (value <= lowMax) return AxisBand.low;
    if (value <= mediumMax) return AxisBand.medium;
    return AxisBand.high;
  }

  static AxisThresholds average(AxisThresholds a, AxisThresholds b) {
    return AxisThresholds(
      lowMax: (a.lowMax + b.lowMax) / 2,
      mediumMax: (a.mediumMax + b.mediumMax) / 2,
    );
  }
}

class BodyTypeBoundaries {
  // Body fat % boundaries
  static const AxisThresholds maleBodyFat =
      AxisThresholds(lowMax: 14.0, mediumMax: 24.0);
  static const AxisThresholds femaleBodyFat =
      AxisThresholds(lowMax: 21.0, mediumMax: 31.0);

  // Lean muscle % (using lean muscle mass / body weight * 100)
  static const AxisThresholds maleLeanMuscle =
      AxisThresholds(lowMax: 33.0, mediumMax: 39.0);
  static const AxisThresholds femaleLeanMuscle =
      AxisThresholds(lowMax: 24.0, mediumMax: 30.0);

  static AxisThresholds bodyFatFor(BiologicalSex sex) {
    switch (sex) {
      case BiologicalSex.male:
        return maleBodyFat;
      case BiologicalSex.female:
        return femaleBodyFat;
      case BiologicalSex.other:
        return AxisThresholds.average(maleBodyFat, femaleBodyFat);
    }
  }

  static AxisThresholds leanMuscleFor(BiologicalSex sex) {
    switch (sex) {
      case BiologicalSex.male:
        return maleLeanMuscle;
      case BiologicalSex.female:
        return femaleLeanMuscle;
      case BiologicalSex.other:
        return AxisThresholds.average(maleLeanMuscle, femaleLeanMuscle);
    }
  }
}

class BodyTypeCalculator {
  static double? calculateLeanMusclePercent({
    required double? leanMuscleMass,
    required double? bodyWeight,
    required WeightUnit weightUnit,
  }) {
    if (leanMuscleMass == null ||
        bodyWeight == null ||
        leanMuscleMass <= 0 ||
        bodyWeight <= 0) {
      return null;
    }

    final leanKg = _toKg(leanMuscleMass, weightUnit);
    final weightKg = _toKg(bodyWeight, weightUnit);
    final value = (leanKg / weightKg) * 100.0;
    return _clamp(value, 5.0, 80.0);
  }

  static double? calculateBodyFatPercentFromWaist({
    required BiologicalSex sex,
    required double? height,
    required LengthUnit heightUnit,
    required double? waist,
    required LengthUnit waistUnit,
  }) {
    if (height == null || waist == null || height <= 0 || waist <= 0) {
      return null;
    }

    final heightCm = _toCm(height, heightUnit);
    final waistCm = _toCm(waist, waistUnit);

    // Relative Fat Mass (RFM): sex-specific constants.
    final constant = switch (sex) {
      BiologicalSex.male => 64.0,
      BiologicalSex.female => 76.0,
      BiologicalSex.other => 70.0, // average of male/female constants
    };

    final value = constant - (20.0 * (heightCm / waistCm));
    return _clamp(value, 2.0, 70.0);
  }

  static double? resolveBodyFatPercent({
    required BiologicalSex sex,
    required double? enteredBodyFatPercent,
    required double? height,
    required LengthUnit heightUnit,
    required double? waist,
    required LengthUnit waistUnit,
  }) {
    if (enteredBodyFatPercent != null && enteredBodyFatPercent > 0) {
      return _clamp(enteredBodyFatPercent, 2.0, 70.0);
    }

    return calculateBodyFatPercentFromWaist(
      sex: sex,
      height: height,
      heightUnit: heightUnit,
      waist: waist,
      waistUnit: waistUnit,
    );
  }

  static BodyType9 classify({
    required BiologicalSex sex,
    required double bodyFatPercent,
    required double leanMusclePercent,
  }) {
    final fatBand = BodyTypeBoundaries.bodyFatFor(sex).bandFor(bodyFatPercent);
    final muscleBand =
        BodyTypeBoundaries.leanMuscleFor(sex).bandFor(leanMusclePercent);

    if (fatBand == AxisBand.low && muscleBand == AxisBand.low) {
      return BodyType9.lowFatLowMuscle;
    }
    if (fatBand == AxisBand.low && muscleBand == AxisBand.medium) {
      return BodyType9.lowFatMediumMuscle;
    }
    if (fatBand == AxisBand.low && muscleBand == AxisBand.high) {
      return BodyType9.lowFatHighMuscle;
    }

    if (fatBand == AxisBand.medium && muscleBand == AxisBand.low) {
      return BodyType9.mediumFatLowMuscle;
    }
    if (fatBand == AxisBand.medium && muscleBand == AxisBand.medium) {
      return BodyType9.mediumFatMediumMuscle;
    }
    if (fatBand == AxisBand.medium && muscleBand == AxisBand.high) {
      return BodyType9.mediumFatHighMuscle;
    }

    if (fatBand == AxisBand.high && muscleBand == AxisBand.low) {
      return BodyType9.highFatLowMuscle;
    }
    if (fatBand == AxisBand.high && muscleBand == AxisBand.medium) {
      return BodyType9.highFatMediumMuscle;
    }
    return BodyType9.highFatHighMuscle;
  }

  static double _toKg(double value, WeightUnit unit) {
    return unit == WeightUnit.kg ? value : value * 0.45359237;
  }

  static double _toCm(double value, LengthUnit unit) {
    return unit == LengthUnit.cm ? value : value * 2.54;
  }

  static double _clamp(double value, double minValue, double maxValue) {
    return max(minValue, min(maxValue, value));
  }
}
