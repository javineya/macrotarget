import 'package:flutter/material.dart';

import 'package:macro_target/data/past_30_days_macro_data.dart';
import 'package:macro_target/data/tracking_models.dart';
import 'package:macro_target/data/tracking_storage.dart';

class CalendarMonthPanel extends StatefulWidget {
  const CalendarMonthPanel({
    super.key,
    this.proteinColor = const Color(0xFF47A9CF),
    this.fatColor = const Color(0xFFE0B85A),
    this.carbColor = const Color(0xFFE27777),
    this.proteinGoalTolerance = 5,
    this.fatGoalTolerance = 5,
    this.carbGoalTolerance = 5,
  });

  final Color proteinColor;
  final Color fatColor;
  final Color carbColor;
  final int proteinGoalTolerance;
  final int fatGoalTolerance;
  final int carbGoalTolerance;

  @override
  State<CalendarMonthPanel> createState() => _CalendarMonthPanelState();
}

class _CalendarMonthPanelState extends State<CalendarMonthPanel> {
  static const double _swipeVelocityThreshold = 180;
  static const Duration _slideDuration = Duration(milliseconds: 260);
  static const Color _panelSurfaceTopColor = Color(0xFF1B2A39);
  static const Color _panelSurfaceBottomColor = Color(0xFF141F2B);
  static const MacroAmount _defaultTarget = MacroAmount(
    protein: 125,
    fat: 55,
    carbs: 125,
  );

  late final DateTime _currentMonth;
  late DateTime _month;
  late DateTime _earliestMonthWithData;
  final Map<String, Map<String, DailyLog>> _monthLogCache =
      <String, Map<String, DailyLog>>{};
  Map<String, DailyLog>? _visibleLogs;
  DateTime? _departingMonth;
  Map<String, DailyLog>? _departingLogs;
  bool _isLoadingMonth = true;
  bool _isNavigating = false;
  bool _isAnimatingTransition = false;
  int _transitionNonce = 0;
  _MonthSlideDirection _slideDirection = _MonthSlideDirection.previous;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
    _month = DateTime(now.year, now.month, 1);
    _earliestMonthWithData = _month;
    _initializeCalendar();
  }

  Future<void> _initializeCalendar() async {
    final Map<String, DailyLog> visibleLogs = await _monthLogsFor(_month);
    final DateTime earliest = await _findEarliestMonthWithData();
    if (!mounted) {
      return;
    }

    setState(() {
      _visibleLogs = visibleLogs;
      _earliestMonthWithData = earliest;
      _isLoadingMonth = false;
    });
  }

  Future<Map<String, DailyLog>> _loadMonthLogsWithSeedData(
    DateTime month,
  ) async {
    final Map<String, DailyLog> storedLogs =
        await TrackingStorage.instance.loadDailyLogsForMonth(
      year: month.year,
      month: month.month,
    );

    final Map<String, DailyLog> merged = <String, DailyLog>{
      ...storedLogs,
    };

    final Map<String, DailyLog> seedLogs = buildPast30DaysMacroLogMap(
      anchorDate: DateTime.now(),
      timezone: DateTime.now().timeZoneName,
    );

    seedLogs.forEach((String key, DailyLog log) {
      final List<String> parts = key.split('-');
      if (parts.length != 3) {
        return;
      }

      final int? year = int.tryParse(parts[0]);
      final int? parsedMonth = int.tryParse(parts[1]);
      if (year != month.year || parsedMonth != month.month) {
        return;
      }

      merged.putIfAbsent(key, () => log);
    });

    return merged;
  }

  Future<Map<String, DailyLog>> _monthLogsFor(DateTime month) async {
    final String cacheKey = _monthCacheKey(month);
    final Map<String, DailyLog>? cachedLogs = _monthLogCache[cacheKey];
    if (cachedLogs != null) {
      return cachedLogs;
    }

    final Map<String, DailyLog> loadedLogs =
        await _loadMonthLogsWithSeedData(month);
    _monthLogCache[cacheKey] = loadedLogs;
    return loadedLogs;
  }

  Future<DateTime> _findEarliestMonthWithData() async {
    final DateTime now = DateTime.now();
    final DateTime earliestSeedDay = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 29));
    DateTime earliest = DateTime(earliestSeedDay.year, earliestSeedDay.month);

    DateTime? earliestStored;
    DateTime cursor = _currentMonth;
    DateTime floor = DateTime(2000, 1, 1);

    while (!cursor.isBefore(floor)) {
      final Map<String, DailyLog> monthLogs =
          await TrackingStorage.instance.loadDailyLogsForMonth(
        year: cursor.year,
        month: cursor.month,
      );

      if (monthLogs.isNotEmpty) {
        earliestStored = cursor;
      }

      cursor = _shiftMonth(cursor, -1);
    }

    if (earliestStored != null && earliestStored.isBefore(earliest)) {
      earliest = earliestStored;
    }

    return earliest;
  }

  bool get _canGoToPreviousMonth => _month.isAfter(_earliestMonthWithData);

  bool get _canGoToNextMonth => _month.isBefore(_currentMonth);

  Future<void> _navigateMonth(
    int deltaMonths,
    _MonthSlideDirection direction,
  ) async {
    if (_isNavigating) {
      return;
    }

    final DateTime nextMonth = _shiftMonth(_month, deltaMonths);
    if (deltaMonths < 0 && !_canGoToPreviousMonth) {
      return;
    }
    if (deltaMonths > 0 && !_canGoToNextMonth) {
      return;
    }

    setState(() {
      _isNavigating = true;
    });

    final Map<String, DailyLog> nextLogs = await _monthLogsFor(nextMonth);
    if (!mounted) {
      return;
    }

    setState(() {
      _slideDirection = direction;
      _departingMonth = _month;
      _departingLogs = _visibleLogs;
      _month = nextMonth;
      _visibleLogs = nextLogs;
      _isNavigating = false;
      _isAnimatingTransition = true;
      _transitionNonce += 1;
    });
  }

  void _goToNextMonth() {
    _navigateMonth(1, _MonthSlideDirection.next);
  }

  void _goToPreviousMonth() {
    _navigateMonth(-1, _MonthSlideDirection.previous);
  }

  void _handleHorizontalSwipe(DragEndDetails details) {
    final double velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < _swipeVelocityThreshold) {
      return;
    }

    if (velocity > 0) {
      _goToPreviousMonth();
      return;
    }

    _goToNextMonth();
  }

  static DateTime _shiftMonth(DateTime month, int deltaMonths) {
    return DateTime(month.year, month.month + deltaMonths, 1);
  }

  String _monthCacheKey(DateTime month) {
    final String year = month.year.toString().padLeft(4, '0');
    final String number = month.month.toString().padLeft(2, '0');
    return '$year-$number';
  }

  bool get _isTransitionLocked => _isNavigating || _isAnimatingTransition;

  void _handleTransitionEnd(int nonce) {
    if (!mounted || nonce != _transitionNonce) {
      return;
    }

    setState(() {
      _departingMonth = null;
      _departingLogs = null;
      _isAnimatingTransition = false;
    });
  }

  bool _isPastDate(DateTime date) {
    final DateTime today = DateTime.now();
    final DateTime normalizedToday =
        DateTime(today.year, today.month, today.day);
    final DateTime normalizedDate = DateTime(date.year, date.month, date.day);
    return normalizedDate.isBefore(normalizedToday);
  }

  Future<void> _handleDayLongPressStart(
    LongPressStartDetails details,
    DateTime date,
    DailyLog? log,
  ) async {
    if (!_isPastDate(date) || _isTransitionLocked) {
      return;
    }

    final _DaySheetMode? mode = await _showDayActionMenu(details);
    if (!mounted || mode == null) {
      return;
    }

    final DailyLog resolvedLog = await _resolveLogForDate(date, log);
    if (!mounted) {
      return;
    }

    if (mode == _DaySheetMode.view) {
      final bool? openEdit = await _showViewSheet(date, resolvedLog);
      if (!mounted || openEdit != true) {
        return;
      }
    }

    final MacroAmount? editedTotals = await _showEditSheet(date, resolvedLog);
    if (!mounted || editedTotals == null) {
      return;
    }

    await _saveEditedLog(date, resolvedLog, editedTotals);
  }

  Future<_DaySheetMode?> _showDayActionMenu(
    LongPressStartDetails details,
  ) async {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        details.globalPosition,
        details.globalPosition,
      ),
      Offset.zero & overlay.size,
    );

    return showMenu<_DaySheetMode>(
      context: context,
      color: _panelSurfaceBottomColor,
      position: position,
      items: const <PopupMenuEntry<_DaySheetMode>>[
        PopupMenuItem<_DaySheetMode>(
          value: _DaySheetMode.view,
          child: Text('View'),
        ),
        PopupMenuItem<_DaySheetMode>(
          value: _DaySheetMode.edit,
          child: Text('Edit'),
        ),
      ],
    );
  }

  Future<DailyLog> _resolveLogForDate(DateTime date, DailyLog? log) async {
    if (log != null) {
      return log;
    }

    final String dateKey = _dateKey(date.year, date.month, date.day);
    final DailyLog? storedLog =
        await TrackingStorage.instance.loadDailyLog(dateKey);
    if (storedLog != null) {
      return storedLog;
    }

    final MacroAmount target = await _resolveTargetForDate(date);
    return DailyLog(
      dateKey: dateKey,
      timezone: DateTime.now().timeZoneName,
      dayBoundary: const DayBoundary(hour: 0, minute: 0),
      totals: const MacroAmount.zero(),
      currentTarget: target,
      targetHistory: <TargetChange>[
        TargetChange(
          changedAt: DateTime(date.year, date.month, date.day, 6),
          target: target,
          source: 'calendar_view_fallback',
        ),
      ],
      entries: const <MacroEntry>[],
      updatedAt: DateTime.now(),
    );
  }

  Future<MacroAmount> _resolveTargetForDate(DateTime date) async {
    final String dateKey = _dateKey(date.year, date.month, date.day);

    DateTime cursor = DateTime(date.year, date.month, 1);
    while (true) {
      final Map<String, DailyLog> monthLogs = await _monthLogsFor(cursor);
      final Iterable<String> eligibleKeys = monthLogs.keys.where(
        (String key) => key.compareTo(dateKey) <= 0,
      );
      if (eligibleKeys.isNotEmpty) {
        final String latestKey = eligibleKeys.reduce(
          (String left, String right) =>
              left.compareTo(right) > 0 ? left : right,
        );
        return monthLogs[latestKey]!.currentTarget;
      }

      final DateTime previousMonth = _shiftMonth(cursor, -1);
      if (previousMonth.isBefore(_earliestMonthWithData)) {
        break;
      }
      cursor = previousMonth;
    }

    cursor = DateTime(date.year, date.month, 1);
    while (!cursor.isAfter(_currentMonth)) {
      final Map<String, DailyLog> monthLogs = await _monthLogsFor(cursor);
      final Iterable<String> eligibleKeys = monthLogs.keys.where(
        (String key) => key.compareTo(dateKey) >= 0,
      );
      if (eligibleKeys.isNotEmpty) {
        final String earliestKey = eligibleKeys.reduce(
          (String left, String right) =>
              left.compareTo(right) < 0 ? left : right,
        );
        return monthLogs[earliestKey]!.currentTarget;
      }

      cursor = _shiftMonth(cursor, 1);
    }

    return _defaultTarget;
  }

  Future<bool?> _showViewSheet(DateTime date, DailyLog log) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return _CalendarLogSheetFrame(
          child: _ViewDailyLogSheet(
            date: date,
            log: log,
            proteinColor: widget.proteinColor,
            fatColor: widget.fatColor,
            carbColor: widget.carbColor,
          ),
        );
      },
    );
  }

  Future<MacroAmount?> _showEditSheet(DateTime date, DailyLog log) {
    return showModalBottomSheet<MacroAmount>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return _CalendarLogSheetFrame(
          child: _EditDailyLogSheet(
            date: date,
            log: log,
            proteinColor: widget.proteinColor,
            fatColor: widget.fatColor,
            carbColor: widget.carbColor,
          ),
        );
      },
    );
  }

  Future<void> _saveEditedLog(
    DateTime date,
    DailyLog originalLog,
    MacroAmount totals,
  ) async {
    final DailyLog updatedLog = DailyLog(
      dateKey: originalLog.dateKey,
      timezone: originalLog.timezone,
      dayBoundary: originalLog.dayBoundary,
      totals: totals,
      currentTarget: originalLog.currentTarget,
      targetHistory: originalLog.targetHistory,
      entries: <MacroEntry>[
        MacroEntry(
          id: 'calendar-edit-${DateTime.now().microsecondsSinceEpoch}',
          loggedAt: DateTime.now(),
          delta: totals,
          source: 'calendar_edit',
          note: 'Edited from calendar',
        ),
      ],
      updatedAt: DateTime.now(),
    );

    await TrackingStorage.instance.saveDailyLog(updatedLog);

    final String cacheKey = _monthCacheKey(DateTime(date.year, date.month, 1));
    final Map<String, DailyLog> nextMonthLogs = <String, DailyLog>{
      ...(_monthLogCache[cacheKey] ?? <String, DailyLog>{}),
      updatedLog.dateKey: updatedLog,
    };

    setState(() {
      _monthLogCache[cacheKey] = nextMonthLogs;
      if (_month.year == date.year && _month.month == date.month) {
        _visibleLogs = nextMonthLogs;
      }
    });

    _showAddedSnackBar();
  }

  void _showAddedSnackBar() {
    final Size screenSize = MediaQuery.sizeOf(context);
    final double capsuleWidth = screenSize.width * 0.45;
    final double capsuleHeight = screenSize.height * 0.05;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: capsuleWidth,
        backgroundColor: _panelSurfaceBottomColor,
        elevation: 0,
        shape: const StadiumBorder(
          side: BorderSide(
            color: Color(0xFF3A4E62),
            width: 1.5,
          ),
        ),
        padding: EdgeInsets.zero,
        content: SizedBox(
          height: capsuleHeight,
          child: const Center(
            child: Text(
              'Added.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFE7EEF6),
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Offset _slideEndOffset() {
    return _slideDirection == _MonthSlideDirection.previous
        ? const Offset(1, 0)
        : const Offset(-1, 0);
  }

  Offset _slideBeginOffset() {
    return _slideDirection == _MonthSlideDirection.previous
        ? const Offset(-1, 0)
        : const Offset(1, 0);
  }

  Widget _buildAnimatedMonthCard() {
    final Map<String, DailyLog> logs = _visibleLogs ?? <String, DailyLog>{};
    final Widget currentMonthCard = _CalendarMonthCard(
      key: ValueKey<String>(_monthCacheKey(_month)),
      month: _month,
      logs: logs,
      proteinColor: widget.proteinColor,
      fatColor: widget.fatColor,
      carbColor: widget.carbColor,
      proteinGoalTolerance: widget.proteinGoalTolerance,
      fatGoalTolerance: widget.fatGoalTolerance,
      carbGoalTolerance: widget.carbGoalTolerance,
      backgroundTopColor: _panelSurfaceTopColor,
      backgroundBottomColor: _panelSurfaceBottomColor,
      onDayLongPressStart: _handleDayLongPressStart,
    );
    final bool hasDepartingMonth =
        _departingMonth != null && _departingLogs != null;
    final Widget baseMonthCard =
        _slideDirection == _MonthSlideDirection.next && hasDepartingMonth
            ? _CalendarMonthCard(
                month: _departingMonth!,
                logs: _departingLogs!,
                proteinColor: widget.proteinColor,
                fatColor: widget.fatColor,
                carbColor: widget.carbColor,
                proteinGoalTolerance: widget.proteinGoalTolerance,
                fatGoalTolerance: widget.fatGoalTolerance,
                carbGoalTolerance: widget.carbGoalTolerance,
                backgroundTopColor: _panelSurfaceTopColor,
                backgroundBottomColor: _panelSurfaceBottomColor,
                onDayLongPressStart: _handleDayLongPressStart,
              )
            : currentMonthCard;

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          baseMonthCard,
          if (hasDepartingMonth)
            TweenAnimationBuilder<Offset>(
              key: ValueKey<String>(
                '${_slideDirection.name}-$_transitionNonce-${_monthCacheKey(_month)}',
              ),
              tween: Tween<Offset>(
                begin: _slideDirection == _MonthSlideDirection.previous
                    ? Offset.zero
                    : _slideBeginOffset(),
                end: _slideDirection == _MonthSlideDirection.previous
                    ? _slideEndOffset()
                    : Offset.zero,
              ),
              duration: _slideDuration,
              curve: Curves.easeInOutCubic,
              onEnd: () => _handleTransitionEnd(_transitionNonce),
              builder: (
                BuildContext context,
                Offset offset,
                Widget? child,
              ) {
                return FractionalTranslation(
                  translation: offset,
                  child: child,
                );
              },
              child: _slideDirection == _MonthSlideDirection.previous
                  ? _CalendarMonthCard(
                      month: _departingMonth!,
                      logs: _departingLogs!,
                      proteinColor: widget.proteinColor,
                      fatColor: widget.fatColor,
                      carbColor: widget.carbColor,
                      proteinGoalTolerance: widget.proteinGoalTolerance,
                      fatGoalTolerance: widget.fatGoalTolerance,
                      carbGoalTolerance: widget.carbGoalTolerance,
                      backgroundTopColor: _panelSurfaceTopColor,
                      backgroundBottomColor: _panelSurfaceBottomColor,
                      onDayLongPressStart: _handleDayLongPressStart,
                    )
                  : currentMonthCard,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingMonth || _visibleLogs == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: _handleHorizontalSwipe,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildAnimatedMonthCard(),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Row(
              children: [
                IconButton(
                  onPressed: _canGoToPreviousMonth && !_isTransitionLocked
                      ? _goToPreviousMonth
                      : null,
                  icon: Icon(
                    Icons.chevron_left_rounded,
                    color: _canGoToPreviousMonth
                        ? const Color(0xFFE7EEF6)
                        : const Color(0xFF60758A),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _canGoToNextMonth && !_isTransitionLocked
                      ? _goToNextMonth
                      : null,
                  icon: Icon(
                    Icons.chevron_right_rounded,
                    color: _canGoToNextMonth
                        ? const Color(0xFFE7EEF6)
                        : const Color(0xFF60758A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _dateKey(int year, int month, int day) {
    final String y = year.toString().padLeft(4, '0');
    final String m = month.toString().padLeft(2, '0');
    final String d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String _monthTitle(DateTime date) {
    const List<String> monthNames = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${monthNames[date.month - 1]} ${date.year}';
  }
}

enum _MonthSlideDirection {
  previous,
  next,
}

class _CalendarMonthCard extends StatelessWidget {
  const _CalendarMonthCard({
    super.key,
    required this.month,
    required this.logs,
    required this.proteinColor,
    required this.fatColor,
    required this.carbColor,
    required this.proteinGoalTolerance,
    required this.fatGoalTolerance,
    required this.carbGoalTolerance,
    required this.backgroundTopColor,
    required this.backgroundBottomColor,
    required this.onDayLongPressStart,
  });

  final DateTime month;
  final Map<String, DailyLog> logs;
  final Color proteinColor;
  final Color fatColor;
  final Color carbColor;
  final int proteinGoalTolerance;
  final int fatGoalTolerance;
  final int carbGoalTolerance;
  final Color backgroundTopColor;
  final Color backgroundBottomColor;
  final _CalendarDayLongPressStart onDayLongPressStart;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [backgroundTopColor, backgroundBottomColor],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          SizedBox(
            height: 28,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Center(
                child: Text(
                  _CalendarMonthPanelState._monthTitle(month),
                  style: const TextStyle(
                    color: Color(0xFFE7EEF6),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const _WeekdayHeaderRow(),
          const SizedBox(height: 8),
          Expanded(
            child: _CalendarMonthBody(
              month: month,
              logs: logs,
              proteinColor: proteinColor,
              fatColor: fatColor,
              carbColor: carbColor,
              proteinGoalTolerance: proteinGoalTolerance,
              fatGoalTolerance: fatGoalTolerance,
              carbGoalTolerance: carbGoalTolerance,
              onDayLongPressStart: onDayLongPressStart,
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarMonthBody extends StatelessWidget {
  const _CalendarMonthBody({
    required this.month,
    required this.logs,
    required this.proteinColor,
    required this.fatColor,
    required this.carbColor,
    required this.proteinGoalTolerance,
    required this.fatGoalTolerance,
    required this.carbGoalTolerance,
    required this.onDayLongPressStart,
  });

  final DateTime month;
  final Map<String, DailyLog> logs;
  final Color proteinColor;
  final Color fatColor;
  final Color carbColor;
  final int proteinGoalTolerance;
  final int fatGoalTolerance;
  final int carbGoalTolerance;
  final _CalendarDayLongPressStart onDayLongPressStart;

  @override
  Widget build(BuildContext context) {
    final int daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final int leadingEmptyDays =
        DateTime(month.year, month.month, 1).weekday - 1;
    final int cellCount = ((leadingEmptyDays + daysInMonth + 6) ~/ 7) * 7;

    return GridView.builder(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cellCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (BuildContext context, int index) {
        final int day = index - leadingEmptyDays + 1;
        if (day < 1 || day > daysInMonth) {
          return const SizedBox.shrink();
        }

        final String key = _CalendarMonthPanelState._dateKey(
          month.year,
          month.month,
          day,
        );
        final DateTime date = DateTime(month.year, month.month, day);
        final DailyLog? log = logs[key];
        final _MacroFill fill = _MacroFill.fromLog(
          log,
          proteinTolerance: proteinGoalTolerance,
          fatTolerance: fatGoalTolerance,
          carbTolerance: carbGoalTolerance,
        );

        return _CalendarDayCell(
          date: date,
          day: day,
          log: log,
          fill: fill,
          proteinColor: proteinColor,
          fatColor: fatColor,
          carbColor: carbColor,
          onLongPressStart: onDayLongPressStart,
        );
      },
    );
  }
}

typedef _CalendarDayLongPressStart = Future<void> Function(
  LongPressStartDetails details,
  DateTime date,
  DailyLog? log,
);

enum _DaySheetMode {
  view,
  edit,
}

class _MacroFill {
  const _MacroFill({
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.proteinOvershot,
    required this.fatOvershot,
    required this.carbsOvershot,
    required this.proteinMet,
    required this.fatMet,
    required this.carbsMet,
  });

  final double protein;
  final double fat;
  final double carbs;
  final bool proteinOvershot;
  final bool fatOvershot;
  final bool carbsOvershot;
  final bool proteinMet;
  final bool fatMet;
  final bool carbsMet;

  factory _MacroFill.fromLog(
    DailyLog? log, {
    required int proteinTolerance,
    required int fatTolerance,
    required int carbTolerance,
  }) {
    if (log == null) {
      return const _MacroFill(
        protein: 0,
        fat: 0,
        carbs: 0,
        proteinOvershot: false,
        fatOvershot: false,
        carbsOvershot: false,
        proteinMet: false,
        fatMet: false,
        carbsMet: false,
      );
    }

    final double protein =
        _ratio(log.totals.protein, log.currentTarget.protein);
    final double fat = _ratio(log.totals.fat, log.currentTarget.fat);
    final double carbs = _ratio(log.totals.carbs, log.currentTarget.carbs);
    final bool proteinOvershot = _isOvershot(
      log.totals.protein,
      log.currentTarget.protein,
      proteinTolerance,
    );
    final bool fatOvershot = _isOvershot(
      log.totals.fat,
      log.currentTarget.fat,
      fatTolerance,
    );
    final bool carbsOvershot =
        _isOvershot(log.totals.carbs, log.currentTarget.carbs, carbTolerance);
    final bool proteinMet =
        _isMet(log.totals.protein, log.currentTarget.protein, proteinTolerance);
    final bool fatMet =
        _isMet(log.totals.fat, log.currentTarget.fat, fatTolerance);
    final bool carbsMet =
        _isMet(log.totals.carbs, log.currentTarget.carbs, carbTolerance);

    return _MacroFill(
      protein: protein,
      fat: fat,
      carbs: carbs,
      proteinOvershot: proteinOvershot,
      fatOvershot: fatOvershot,
      carbsOvershot: carbsOvershot,
      proteinMet: proteinMet,
      fatMet: fatMet,
      carbsMet: carbsMet,
    );
  }

  static double _ratio(int value, int target) {
    if (target <= 0) {
      return 0;
    }
    final double raw = value / target;
    return raw.clamp(0.0, 1.0);
  }

  static bool _isOvershot(int value, int target, int tolerance) {
    if (target <= 0) {
      return false;
    }
    final int safeTolerance = tolerance < 0 ? 0 : tolerance;
    return value > target + safeTolerance;
  }

  static bool _isMet(int value, int target, int tolerance) {
    if (target <= 0) {
      return false;
    }
    final int safeTolerance = tolerance < 0 ? 0 : tolerance;
    return (value - target).abs() <= safeTolerance;
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.date,
    required this.day,
    required this.log,
    required this.fill,
    required this.proteinColor,
    required this.fatColor,
    required this.carbColor,
    required this.onLongPressStart,
  });

  final DateTime date;
  final int day;
  final DailyLog? log;
  final _MacroFill fill;
  final Color proteinColor;
  final Color fatColor;
  final Color carbColor;
  final _CalendarDayLongPressStart onLongPressStart;

  @override
  Widget build(BuildContext context) {
    const Color borderColor = Color(0xFF36506A);
    const Color cellBg = Color(0x251D3146);
    const Color textColor = Color(0xFFE7EEF6);

    return GestureDetector(
      onLongPressStart: (LongPressStartDetails details) {
        onLongPressStart(details, date, log);
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cellBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$day',
                style: const TextStyle(
                  color: textColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _MiniFillBar(
                        fill: fill.protein,
                        fillColor: proteinColor,
                        showOvershotCap: fill.proteinOvershot,
                        showMetCap: fill.proteinMet,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: _MiniFillBar(
                        fill: fill.fat,
                        fillColor: fatColor,
                        showOvershotCap: fill.fatOvershot,
                        showMetCap: fill.fatMet,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: _MiniFillBar(
                        fill: fill.carbs,
                        fillColor: carbColor,
                        showOvershotCap: fill.carbsOvershot,
                        showMetCap: fill.carbsMet,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarLogSheetFrame extends StatelessWidget {
  const _CalendarLogSheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.62,
      alignment: Alignment.bottomCenter,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _CalendarMonthPanelState._panelSurfaceTopColor,
              _CalendarMonthPanelState._panelSurfaceBottomColor,
            ],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
        child: child,
      ),
    );
  }
}

class _ViewDailyLogSheet extends StatelessWidget {
  const _ViewDailyLogSheet({
    required this.date,
    required this.log,
    required this.proteinColor,
    required this.fatColor,
    required this.carbColor,
  });

  final DateTime date;
  final DailyLog log;
  final Color proteinColor;
  final Color fatColor;
  final Color carbColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _formatSheetDate(date),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFE7EEF6),
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: _DailyMacroPanel(
            totals: log.totals,
            target: log.currentTarget,
            proteinColor: proteinColor,
            fatColor: fatColor,
            carbColor: carbColor,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE7EEF6),
                  side: const BorderSide(color: Color(0xFF3A4E62), width: 1.2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Edit'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2A6C96),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EditDailyLogSheet extends StatefulWidget {
  const _EditDailyLogSheet({
    required this.date,
    required this.log,
    required this.proteinColor,
    required this.fatColor,
    required this.carbColor,
  });

  final DateTime date;
  final DailyLog log;
  final Color proteinColor;
  final Color fatColor;
  final Color carbColor;

  @override
  State<_EditDailyLogSheet> createState() => _EditDailyLogSheetState();
}

class _EditDailyLogSheetState extends State<_EditDailyLogSheet> {
  late final TextEditingController _proteinController;
  late final TextEditingController _fatController;
  late final TextEditingController _carbController;
  bool _proteinClearedOnTap = false;
  bool _fatClearedOnTap = false;
  bool _carbClearedOnTap = false;

  int _protein = 0;
  int _fat = 0;
  int _carbs = 0;

  @override
  void initState() {
    super.initState();
    _protein = widget.log.totals.protein;
    _fat = widget.log.totals.fat;
    _carbs = widget.log.totals.carbs;
    _proteinController = TextEditingController(text: '$_protein');
    _fatController = TextEditingController(text: '$_fat');
    _carbController = TextEditingController(text: '$_carbs');
  }

  @override
  void dispose() {
    _proteinController.dispose();
    _fatController.dispose();
    _carbController.dispose();
    super.dispose();
  }

  void _updateValue(String macro, String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final int? parsedValue = int.tryParse(trimmed);
    if (parsedValue == null) {
      return;
    }

    final int parsed = parsedValue < 0 ? 0 : parsedValue;
    setState(() {
      if (macro == 'P') {
        _protein = parsed;
      } else if (macro == 'F') {
        _fat = parsed;
      } else {
        _carbs = parsed;
      }
    });
  }

  void _clearInputOnFirstTap(String macro) {
    if (macro == 'P') {
      if (_proteinClearedOnTap) {
        return;
      }
      _proteinController.clear();
      _proteinClearedOnTap = true;
      return;
    }

    if (macro == 'F') {
      if (_fatClearedOnTap) {
        return;
      }
      _fatController.clear();
      _fatClearedOnTap = true;
      return;
    }

    if (_carbClearedOnTap) {
      return;
    }
    _carbController.clear();
    _carbClearedOnTap = true;
  }

  @override
  Widget build(BuildContext context) {
    final MacroAmount totals = MacroAmount(
      protein: _protein,
      fat: _fat,
      carbs: _carbs,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _formatSheetDate(widget.date),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFE7EEF6),
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: _DailyMacroPanel(
                  totals: totals,
                  target: widget.log.currentTarget,
                  proteinColor: widget.proteinColor,
                  fatColor: widget.fatColor,
                  carbColor: widget.carbColor,
                  isCompact: true,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.76,
                        child: _MacroInputField(
                          controller: _proteinController,
                          onTap: () => _clearInputOnFirstTap('P'),
                          onChanged: (String value) => _updateValue('P', value),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.76,
                        child: _MacroInputField(
                          controller: _fatController,
                          onTap: () => _clearInputOnFirstTap('F'),
                          onChanged: (String value) => _updateValue('F', value),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.76,
                        child: _MacroInputField(
                          controller: _carbController,
                          onTap: () => _clearInputOnFirstTap('C'),
                          onChanged: (String value) => _updateValue('C', value),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE7EEF6),
                  side: const BorderSide(color: Color(0xFF3A4E62), width: 1.2),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(totals),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2A6C96),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DailyMacroPanel extends StatelessWidget {
  const _DailyMacroPanel({
    required this.totals,
    required this.target,
    required this.proteinColor,
    required this.fatColor,
    required this.carbColor,
    this.isCompact = false,
  });

  final MacroAmount totals;
  final MacroAmount target;
  final Color proteinColor;
  final Color fatColor;
  final Color carbColor;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final int maxTarget = <int>[
      target.protein,
      target.fat,
      target.carbs,
      1,
    ].reduce((int left, int right) => left > right ? left : right);

    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _MacroSheetBar(
                value: totals.protein,
                target: target.protein,
                maxTarget: maxTarget,
                color: proteinColor,
                isCompact: isCompact,
              ),
              _MacroSheetBar(
                value: totals.fat,
                target: target.fat,
                maxTarget: maxTarget,
                color: fatColor,
                isCompact: isCompact,
              ),
              _MacroSheetBar(
                value: totals.carbs,
                target: target.carbs,
                maxTarget: maxTarget,
                color: carbColor,
                isCompact: isCompact,
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: isCompact ? 6 : 8),
          child: const Row(
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    'Protein',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE7EEF6),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Fat',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE7EEF6),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Carbs',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE7EEF6),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MacroSheetBar extends StatelessWidget {
  const _MacroSheetBar({
    required this.value,
    required this.target,
    required this.maxTarget,
    required this.color,
    this.isCompact = false,
  });

  final int value;
  final int target;
  final int maxTarget;
  final Color color;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final double capHeight = isCompact ? 22 : 26;
    final double highlightInset = isCompact ? 8 : 8;
    final double targetFraction =
        (maxTarget <= 0 ? 0.0 : target / maxTarget).clamp(0.0, 1.0).toDouble();
    final double cappedRatio =
        (target <= 0 ? 0 : value / target).clamp(0, 1).toDouble();
    final int targetDelta = value - target;
    final bool isOverTarget = targetDelta > 0;
    final bool isInGoalBand = targetDelta.abs() <= 3;
    final bool isOvershotBeyondBand = targetDelta > 3;
    final String targetDeltaLabel =
        isOverTarget ? '+$targetDelta' : '$targetDelta';
    final Color capFillColor = isInGoalBand
        ? const Color(0xFF24452A)
        : isOvershotBeyondBand
            ? const Color(0xFF4A2626)
            : Colors.transparent;
    const Color capBorderColor = Color(0xFF9CB2C6);
    final Color capTextColor = isInGoalBand
        ? const Color(0xFF9EDBA8)
        : isOvershotBeyondBand
            ? const Color(0xFFFFB2B2)
            : const Color(0xFFE6EEF8);

    return Expanded(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FractionallySizedBox(
          widthFactor: isCompact ? 0.76 : 0.7,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double availableBodyHeight =
                  (constraints.maxHeight - (capHeight * 2) - highlightInset)
                      .clamp(0.0, double.infinity);
              final double bodyHeight = availableBodyHeight * targetFraction;
              final double totalHeight =
                  bodyHeight + (capHeight * 2) + highlightInset;

              return Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  height: totalHeight,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF172331),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: Color(0x14FFFFFF),
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          child: DecoratedBox(
                            position: DecorationPosition.foreground,
                            decoration: const BoxDecoration(
                              border: Border(
                                top:
                                    BorderSide(color: capBorderColor, width: 3),
                                left:
                                    BorderSide(color: capBorderColor, width: 3),
                                right:
                                    BorderSide(color: capBorderColor, width: 3),
                                bottom:
                                    BorderSide(color: capBorderColor, width: 3),
                              ),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                            ),
                            child: ClipRRect(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(6)),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    height: capHeight,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: capFillColor,
                                      border: const Border(
                                        bottom: BorderSide(
                                          color: capBorderColor,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      targetDeltaLabel,
                                      style: TextStyle(
                                        fontSize: isCompact ? 12 : 14,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.25,
                                        color: capTextColor,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: bodyHeight,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        const DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: Color(0x26FFFFFF),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.bottomCenter,
                                          child: FractionallySizedBox(
                                            heightFactor: cappedRatio,
                                            widthFactor: 1,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [
                                                    color.withValues(
                                                        alpha: 0.72),
                                                    color,
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        CustomPaint(
                                          painter: _MacroSheetGraduationPainter(
                                            target: target,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    height: capHeight,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: capFillColor,
                                      border: const Border(
                                        top: BorderSide(
                                          color: capBorderColor,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      '$value',
                                      style: TextStyle(
                                        fontSize: isCompact ? 12 : 14,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.25,
                                        color: capTextColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MacroSheetGraduationPainter extends CustomPainter {
  const _MacroSheetGraduationPainter({required this.target});

  final int target;

  @override
  void paint(Canvas canvas, Size size) {
    if (target <= 0 || size.height <= 0 || size.width <= 0) {
      return;
    }

    final Paint tickPaint = Paint()
      ..color = const Color(0xCCB3C5D6)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final double pixelsPerGram = size.height / target;

    for (int gram = 1; gram < target; gram++) {
      if (gram % 5 != 0) {
        continue;
      }

      final double y = size.height - (gram * pixelsPerGram);
      final double tickLength = gram % 10 == 0 ? size.width : size.width * 0.5;

      canvas.drawLine(
        Offset(0, y),
        Offset(tickLength, y),
        tickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MacroSheetGraduationPainter oldDelegate) {
    return oldDelegate.target != target;
  }
}

class _MacroInputField extends StatelessWidget {
  const _MacroInputField({
    required this.controller,
    required this.onTap,
    required this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onTap;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      onTap: onTap,
      onChanged: onChanged,
      textAlign: TextAlign.center,
      textAlignVertical: TextAlignVertical.center,
      style: const TextStyle(
        color: Color(0xFFE7EEF6),
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0x251D3146),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF36506A), width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF36506A), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6AA8D4), width: 1.4),
        ),
      ),
    );
  }
}

String _formatSheetDate(DateTime date) {
  const List<String> monthNames = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  return '${monthNames[date.month - 1]} ${date.day}, ${date.year}';
}

class _MiniFillBar extends StatelessWidget {
  const _MiniFillBar({
    required this.fill,
    required this.fillColor,
    this.showOvershotCap = false,
    this.showMetCap = false,
  });

  static const bool _showOvershootCapIndicator = true;
  static const bool _showMetCapIndicator = true;
  static const Color _overshootCapColor = Color(0xFFD96565);
  static const Color _metCapColor = Color(0xFF5FB879);
  static const double _overshootCapHeight = 2;
  static const double _overshootCapRaise = 3;

  final double fill;
  final Color fillColor;
  final bool showOvershotCap;
  final bool showMetCap;

  @override
  Widget build(BuildContext context) {
    const Color borderColor = Color(0xFF89A6C2);
    const Color emptyColor = Color(0x12000000);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: emptyColor,
              border: Border.all(color: borderColor, width: 1),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: fill,
                widthFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_showOvershootCapIndicator && showOvershotCap)
          const Positioned(
            top: -_overshootCapRaise,
            left: 0,
            right: 0,
            child: SizedBox(
              height: _overshootCapHeight,
              child: ColoredBox(color: _overshootCapColor),
            ),
          ),
        if (_showMetCapIndicator && showMetCap && !showOvershotCap)
          const Positioned(
            top: -_overshootCapRaise,
            left: 0,
            right: 0,
            child: SizedBox(
              height: _overshootCapHeight,
              child: ColoredBox(color: _metCapColor),
            ),
          ),
      ],
    );
  }
}

class _WeekdayHeaderRow extends StatelessWidget {
  const _WeekdayHeaderRow();

  @override
  Widget build(BuildContext context) {
    const List<String> labels = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const TextStyle style = TextStyle(
      color: Color(0xFF9DB4CA),
      fontSize: 10,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    );

    return Row(
      children: labels
          .map(
            (String label) => Expanded(
              child: Center(
                child: Text(label, style: style),
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}
