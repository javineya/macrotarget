class MacroAmount {
  const MacroAmount({
    required this.protein,
    required this.fat,
    required this.carbs,
  });

  const MacroAmount.zero()
      : protein = 0,
        fat = 0,
        carbs = 0;

  final int protein;
  final int fat;
  final int carbs;

  MacroAmount copyWith({
    int? protein,
    int? fat,
    int? carbs,
  }) {
    return MacroAmount(
      protein: protein ?? this.protein,
      fat: fat ?? this.fat,
      carbs: carbs ?? this.carbs,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'protein': protein,
      'fat': fat,
      'carbs': carbs,
    };
  }

  factory MacroAmount.fromJson(Map<String, dynamic> json) {
    return MacroAmount(
      protein: (json['protein'] as num?)?.toInt() ?? 0,
      fat: (json['fat'] as num?)?.toInt() ?? 0,
      carbs: (json['carbs'] as num?)?.toInt() ?? 0,
    );
  }
}

class DayBoundary {
  const DayBoundary({
    required this.hour,
    required this.minute,
  });

  final int hour;
  final int minute;

  int get totalMinutes => (hour * 60) + minute;

  factory DayBoundary.fromTotalMinutes(int totalMinutes) {
    final int safeMinutes = totalMinutes.clamp(0, 1439);
    return DayBoundary(
      hour: safeMinutes ~/ 60,
      minute: safeMinutes % 60,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'hour': hour,
      'minute': minute,
    };
  }

  factory DayBoundary.fromJson(Map<String, dynamic> json) {
    return DayBoundary(
      hour: (json['hour'] as num?)?.toInt() ?? 0,
      minute: (json['minute'] as num?)?.toInt() ?? 0,
    );
  }
}

class TargetChange {
  const TargetChange({
    required this.changedAt,
    required this.target,
    this.source,
  });

  final DateTime changedAt;
  final MacroAmount target;
  final String? source;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'changedAt': changedAt.toIso8601String(),
      'target': target.toJson(),
      'source': source,
    };
  }

  factory TargetChange.fromJson(Map<String, dynamic> json) {
    return TargetChange(
      changedAt: DateTime.parse(json['changedAt'] as String),
      target: MacroAmount.fromJson(json['target'] as Map<String, dynamic>),
      source: json['source'] as String?,
    );
  }
}

class MacroEntry {
  const MacroEntry({
    required this.id,
    required this.loggedAt,
    required this.delta,
    required this.source,
    this.note,
  });

  final String id;
  final DateTime loggedAt;
  final MacroAmount delta;
  final String source;
  final String? note;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'loggedAt': loggedAt.toIso8601String(),
      'delta': delta.toJson(),
      'source': source,
      'note': note,
    };
  }

  factory MacroEntry.fromJson(Map<String, dynamic> json) {
    return MacroEntry(
      id: json['id'] as String,
      loggedAt: DateTime.parse(json['loggedAt'] as String),
      delta: MacroAmount.fromJson(json['delta'] as Map<String, dynamic>),
      source: json['source'] as String? ?? 'manual',
      note: json['note'] as String?,
    );
  }
}

class DailyLog {
  const DailyLog({
    required this.dateKey,
    required this.timezone,
    required this.dayBoundary,
    required this.totals,
    required this.currentTarget,
    required this.targetHistory,
    required this.entries,
    required this.updatedAt,
  });

  final String dateKey;
  final String timezone;
  final DayBoundary dayBoundary;
  final MacroAmount totals;
  final MacroAmount currentTarget;
  final List<TargetChange> targetHistory;
  final List<MacroEntry> entries;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'dateKey': dateKey,
      'timezone': timezone,
      'dayBoundary': dayBoundary.toJson(),
      'totals': totals.toJson(),
      'currentTarget': currentTarget.toJson(),
      'targetHistory':
          targetHistory.map((TargetChange x) => x.toJson()).toList(),
      'entries': entries.map((MacroEntry x) => x.toJson()).toList(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DailyLog.fromJson(Map<String, dynamic> json) {
    return DailyLog(
      dateKey: json['dateKey'] as String,
      timezone: json['timezone'] as String,
      dayBoundary:
          DayBoundary.fromJson(json['dayBoundary'] as Map<String, dynamic>),
      totals: MacroAmount.fromJson(json['totals'] as Map<String, dynamic>),
      currentTarget:
          MacroAmount.fromJson(json['currentTarget'] as Map<String, dynamic>),
      targetHistory: (json['targetHistory'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic x) => TargetChange.fromJson(x as Map<String, dynamic>))
          .toList(),
      entries: (json['entries'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic x) => MacroEntry.fromJson(x as Map<String, dynamic>))
          .toList(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

enum UnitsPreference {
  grams,
  ounces,
}

class UserPreferences {
  const UserPreferences({
    required this.units,
    required this.dayBoundary,
  });

  final UnitsPreference units;
  final DayBoundary dayBoundary;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'units': units.name,
      'dayBoundary': dayBoundary.toJson(),
    };
  }

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    final String rawUnits =
        json['units'] as String? ?? UnitsPreference.grams.name;
    final UnitsPreference units = UnitsPreference.values.firstWhere(
      (UnitsPreference value) => value.name == rawUnits,
      orElse: () => UnitsPreference.grams,
    );

    return UserPreferences(
      units: units,
      dayBoundary: DayBoundary.fromJson(
          json['dayBoundary'] as Map<String, dynamic>? ??
              const <String, dynamic>{}),
    );
  }
}
