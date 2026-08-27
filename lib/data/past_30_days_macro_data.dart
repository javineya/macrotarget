import 'tracking_models.dart';

const MacroAmount _defaultTarget = MacroAmount(
  protein: 125,
  fat: 55,
  carbs: 125,
);

const DayBoundary _defaultDayBoundary = DayBoundary(hour: 0, minute: 0);

/// Builds a 30-day dataset ending at [anchorDate] (or today when omitted).
///
/// The returned logs intentionally mix:
/// - under target days
/// - over target days
/// - exact target days
/// - mixed over/under by macro
List<DailyLog> buildPast30DaysMacroLogs({
  DateTime? anchorDate,
  MacroAmount target = _defaultTarget,
  String timezone = 'local',
}) {
  final DateTime end = _dateOnly(anchorDate ?? DateTime.now());

  return List<DailyLog>.generate(30, (int index) {
    // Index 0 is the oldest day in the 30-day window.
    final int daysAgo = 29 - index;
    final DateTime day = end.subtract(Duration(days: daysAgo));
    final _Pattern pattern = _Pattern.values[index % _Pattern.values.length];
    final MacroAmount totals = _totalsForPattern(pattern, target);

    return DailyLog(
      dateKey: _dateKey(day),
      timezone: timezone,
      dayBoundary: _defaultDayBoundary,
      totals: totals,
      currentTarget: target,
      targetHistory: <TargetChange>[
        TargetChange(
          changedAt: day.add(const Duration(hours: 6)),
          target: target,
          source: 'test_seed',
        ),
      ],
      entries: <MacroEntry>[
        MacroEntry(
          id: 'seed-${_dateKey(day)}',
          loggedAt: day.add(const Duration(hours: 20, minutes: 30)),
          delta: totals,
          source: 'test_seed',
          note: pattern.name,
        ),
      ],
      updatedAt: day.add(const Duration(hours: 22)),
    );
  });
}

Map<String, DailyLog> buildPast30DaysMacroLogMap({
  DateTime? anchorDate,
  MacroAmount target = _defaultTarget,
  String timezone = 'local',
}) {
  final List<DailyLog> logs = buildPast30DaysMacroLogs(
    anchorDate: anchorDate,
    target: target,
    timezone: timezone,
  );
  return <String, DailyLog>{
    for (final DailyLog log in logs) log.dateKey: log,
  };
}

DateTime _dateOnly(DateTime input) {
  return DateTime(input.year, input.month, input.day);
}

String _dateKey(DateTime date) {
  final String y = date.year.toString().padLeft(4, '0');
  final String m = date.month.toString().padLeft(2, '0');
  final String d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

enum _Pattern {
  exact,
  slightUnder,
  moderateOver,
  mixedHighProteinLowCarb,
  mixedLowProteinHighCarb,
  heavyOver,
  lowDay,
  carbOverFatUnder,
  proteinOverExactOthers,
  nearExact,
}

MacroAmount _totalsForPattern(_Pattern pattern, MacroAmount target) {
  int scaled(int value, double factor) => (value * factor).round();

  switch (pattern) {
    case _Pattern.exact:
      return target;
    case _Pattern.slightUnder:
      return MacroAmount(
        protein: scaled(target.protein, 0.92),
        fat: scaled(target.fat, 0.9),
        carbs: scaled(target.carbs, 0.91),
      );
    case _Pattern.moderateOver:
      return MacroAmount(
        protein: scaled(target.protein, 1.14),
        fat: scaled(target.fat, 1.2),
        carbs: scaled(target.carbs, 1.1),
      );
    case _Pattern.mixedHighProteinLowCarb:
      return MacroAmount(
        protein: scaled(target.protein, 1.22),
        fat: scaled(target.fat, 0.96),
        carbs: scaled(target.carbs, 0.78),
      );
    case _Pattern.mixedLowProteinHighCarb:
      return MacroAmount(
        protein: scaled(target.protein, 0.8),
        fat: scaled(target.fat, 1.03),
        carbs: scaled(target.carbs, 1.25),
      );
    case _Pattern.heavyOver:
      return MacroAmount(
        protein: scaled(target.protein, 1.35),
        fat: scaled(target.fat, 1.4),
        carbs: scaled(target.carbs, 1.32),
      );
    case _Pattern.lowDay:
      return MacroAmount(
        protein: scaled(target.protein, 0.62),
        fat: scaled(target.fat, 0.68),
        carbs: scaled(target.carbs, 0.58),
      );
    case _Pattern.carbOverFatUnder:
      return MacroAmount(
        protein: scaled(target.protein, 0.98),
        fat: scaled(target.fat, 0.74),
        carbs: scaled(target.carbs, 1.28),
      );
    case _Pattern.proteinOverExactOthers:
      return MacroAmount(
        protein: scaled(target.protein, 1.3),
        fat: target.fat,
        carbs: target.carbs,
      );
    case _Pattern.nearExact:
      return MacroAmount(
        protein: scaled(target.protein, 1.02),
        fat: scaled(target.fat, 0.98),
        carbs: scaled(target.carbs, 1.0),
      );
  }
}
