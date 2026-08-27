import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/services.dart';
import 'package:macro_target/data/tracking_models.dart';
import 'package:macro_target/data/tracking_storage.dart';
import 'package:macro_target/screens/calendar_month_view.dart';
import 'package:macro_target/screens/shortcut_panel.dart';
import 'package:macro_target/screens/user_info_panel.dart';
import 'dart:async';

enum _InfoPanelView { macros, shortcutPanel, calendar, user }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TrackingStorage.instance.init();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: _MacroHomePageState.appBgTop,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: _MacroHomePageState.appBgBottom,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: _MacroHomePageState.appBgBottom,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    ),
  );
  runApp(const MacroTargetPrototypeApp());
}

class MacroTargetPrototypeApp extends StatelessWidget {
  const MacroTargetPrototypeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _MacroHomePageState.appBgBottom,
        colorScheme: const ColorScheme.dark(
          primary: _MacroHomePageState.controlButtonColor,
          secondary: _MacroHomePageState.proteinColor,
          surface: _MacroHomePageState.panelColor,
          onSurface: _MacroHomePageState.textPrimary,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            color: _MacroHomePageState.textPrimary,
            letterSpacing: 0.2,
          ),
          bodyMedium: TextStyle(
            color: _MacroHomePageState.textPrimary,
            letterSpacing: 0.2,
          ),
        ),
      ),
      home: const MacroHomePage(),
    );
  }
}

class MacroHomePage extends StatefulWidget {
  const MacroHomePage({super.key});

  @override
  State<MacroHomePage> createState() => _MacroHomePageState();
}

class _MacroHomePageState extends State<MacroHomePage>
    with WidgetsBindingObserver {
  static const Color appBgTop = Color(0xFF0F1620);
  static const Color appBgBottom = Color(0xFF090E15);
  static const Color panelColor = Color(0xFF141F2B);
  static const Color proteinColor = Color(0xFF47A9CF);
  static const Color fatColor = Color(0xFFE0B85A);
  static const Color carbColor = Color(0xFFE27777);
  static const Color controlButtonColor = Color(0xFF2A6C96);
  static const Color controlButtonBorder = Color(0xFF1D4D6D);
  static const Color addModeColor = Color(0xFF3B8A53);
  static const Color addModeBorder = Color(0xFF2C6A40);
  static const Color subtractModeColor = Color(0xFFB24F4F);
  static const Color subtractModeBorder = Color(0xFF8D3D3D);
  static const Color selectedHighlightColor = Color(0xFF274D6A);
  static const Color textPrimary = Color(0xFFE7EEF6);

  static const double panelRadius = 22;

  static int _tolerancePercent(GoalToleranceLevel level) {
    switch (level) {
      case GoalToleranceLevel.strict:
        return 5;
      case GoalToleranceLevel.normal:
        return 10;
      case GoalToleranceLevel.loose:
        return 15;
    }
  }

  static int _toleranceMinFloor(GoalToleranceLevel level) {
    switch (level) {
      case GoalToleranceLevel.strict:
        return 3;
      case GoalToleranceLevel.normal:
        return 5;
      case GoalToleranceLevel.loose:
        return 8;
    }
  }

  static int _computeToleranceGrams(int target, GoalToleranceLevel level) {
    final int percent = _tolerancePercent(level);
    final int floor = _toleranceMinFloor(level);
    final int computed = ((target * percent) / 100).round();
    return computed < floor ? floor : computed;
  }

  final Map<String, int> _macroTargets = <String, int>{
    'P': 125,
    'F': 55,
    'C': 125,
  };

  final Map<String, int> _macroValues = <String, int>{
    'P': 0,
    'F': 0,
    'C': 0,
  };

  final Map<String, bool> _macroLocks = <String, bool>{
    'P': false,
    'F': false,
    'C': false,
  };

  final Map<String, int> _lockShakeNonce = <String, int>{
    'P': 0,
    'F': 0,
    'C': 0,
  };
  final GlobalKey _quickActionsKey = GlobalKey();
  final GlobalKey _infoPanelKey = GlobalKey();

  final List<int> _increments = <int>[1, 5, 10, 25];
  String _selectedMacro = 'P';
  bool _isAddMode = true;
  _InfoPanelView _activeInfoPanel = _InfoPanelView.macros;
  UserInfoDraft _userInfoDraft = const UserInfoDraft.defaults();

  DayBoundary get _currentDayBoundary => DayBoundary(
        hour: _userInfoDraft.dayStartHour,
        minute: _userInfoDraft.dayStartMinute,
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restoreFromStorage();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_persistCurrentState());
    }
  }

  Future<void> _persistCurrentState() async {
    await _persistCurrentStateWithOptions();
  }

  Future<void> _persistCurrentStateWithOptions({
    bool recordTargetChange = false,
  }) async {
    await TrackingStorage.instance
        .saveUserDraftRaw(_draftToJson(_userInfoDraft));
    await _persistDailyLog(recordTargetChange: recordTargetChange);
    await TrackingStorage.instance.flushAll();
  }

  Future<void> _restoreFromStorage() async {
    final TrackingStorage storage = TrackingStorage.instance;
    final Map<String, dynamic>? rawDraft = await storage.loadUserDraftRaw();

    UserInfoDraft restoredDraft = _userInfoDraft;
    final Map<String, int> restoredMacroValues = <String, int>{
      'P': _macroValues['P'] ?? 0,
      'F': _macroValues['F'] ?? 0,
      'C': _macroValues['C'] ?? 0,
    };
    final Map<String, bool> restoredMacroLocks = <String, bool>{
      'P': _macroLocks['P'] ?? false,
      'F': _macroLocks['F'] ?? false,
      'C': _macroLocks['C'] ?? false,
    };
    String restoredSelectedMacro = _selectedMacro;
    bool restoredIsAddMode = _isAddMode;

    if (rawDraft != null) {
      restoredDraft = _draftFromJson(rawDraft);

      restoredMacroValues['P'] = (rawDraft['macroValueP'] as num?)?.toInt() ??
          (restoredMacroValues['P'] ?? 0);
      restoredMacroValues['F'] = (rawDraft['macroValueF'] as num?)?.toInt() ??
          (restoredMacroValues['F'] ?? 0);
      restoredMacroValues['C'] = (rawDraft['macroValueC'] as num?)?.toInt() ??
          (restoredMacroValues['C'] ?? 0);

      restoredMacroLocks['P'] =
          rawDraft['macroLockP'] as bool? ?? (restoredMacroLocks['P'] ?? false);
      restoredMacroLocks['F'] =
          rawDraft['macroLockF'] as bool? ?? (restoredMacroLocks['F'] ?? false);
      restoredMacroLocks['C'] =
          rawDraft['macroLockC'] as bool? ?? (restoredMacroLocks['C'] ?? false);

      final String candidateSelected =
          rawDraft['selectedMacro'] as String? ?? _selectedMacro;
      if (candidateSelected == 'P' ||
          candidateSelected == 'F' ||
          candidateSelected == 'C') {
        restoredSelectedMacro = candidateSelected;
      }
      restoredIsAddMode = rawDraft['isAddMode'] as bool? ?? _isAddMode;
    }

    final String dateKey =
        TrackingStorage.dateKeyForBoundary(_currentDayBoundary);
    final DailyLog? todayLog = await storage.loadDailyLog(dateKey);

    if (!mounted) {
      return;
    }

    setState(() {
      _userInfoDraft = restoredDraft;
      _macroTargets['P'] = restoredDraft.proteinTarget;
      _macroTargets['F'] = restoredDraft.fatTarget;
      _macroTargets['C'] = restoredDraft.carbTarget;
      _macroValues['P'] = restoredMacroValues['P'] ?? 0;
      _macroValues['F'] = restoredMacroValues['F'] ?? 0;
      _macroValues['C'] = restoredMacroValues['C'] ?? 0;
      _macroLocks['P'] = restoredMacroLocks['P'] ?? false;
      _macroLocks['F'] = restoredMacroLocks['F'] ?? false;
      _macroLocks['C'] = restoredMacroLocks['C'] ?? false;
      _selectedMacro = restoredSelectedMacro;
      _isAddMode = restoredIsAddMode;
      _activeInfoPanel = _InfoPanelView.macros;

      if (todayLog != null) {
        _macroValues['P'] = todayLog.totals.protein;
        _macroValues['F'] = todayLog.totals.fat;
        _macroValues['C'] = todayLog.totals.carbs;

        _macroTargets['P'] = todayLog.currentTarget.protein;
        _macroTargets['F'] = todayLog.currentTarget.fat;
        _macroTargets['C'] = todayLog.currentTarget.carbs;

        _userInfoDraft = _userInfoDraft.copyWith(
          proteinTarget: todayLog.currentTarget.protein,
          fatTarget: todayLog.currentTarget.fat,
          carbTarget: todayLog.currentTarget.carbs,
        );
      }
    });
  }

  void _applyIncrement(int amount) {
    if (_macroLocks[_selectedMacro] ?? false) {
      setState(() {
        _lockShakeNonce[_selectedMacro] =
            (_lockShakeNonce[_selectedMacro] ?? 0) + 1;
      });
      return;
    }

    setState(() {
      final int currentValue = _macroValues[_selectedMacro] ?? 0;
      final int nextValue =
          _isAddMode ? currentValue + amount : currentValue - amount;
      _macroValues[_selectedMacro] = nextValue < 0 ? 0 : nextValue;
    });

    unawaited(_persistCurrentState());
  }

  void _handleShortcutEntryTap(ShortcutFoodEntry entry) {
    final int protein = entry.protein.round();
    final int fat = entry.fat.round();
    final int carbs = entry.carbs.round();

    setState(() {
      _macroValues['P'] = (_macroValues['P'] ?? 0) + protein;
      _macroValues['F'] = (_macroValues['F'] ?? 0) + fat;
      _macroValues['C'] = (_macroValues['C'] ?? 0) + carbs;
      _activeInfoPanel = _InfoPanelView.macros;
    });

    final Size screenSize = MediaQuery.sizeOf(context);
    final double capsuleWidth = screenSize.width * 0.45;
    final double capsuleHeight = screenSize.height * 0.05;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: capsuleWidth,
        backgroundColor: panelColor,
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
                color: textPrimary,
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

    unawaited(_persistCurrentState());
  }

  void _toggleMacroLock(String macro) {
    setState(() {
      _macroLocks[macro] = !(_macroLocks[macro] ?? false);
    });
    unawaited(_persistCurrentState());
  }

  void _setInfoPanel(_InfoPanelView view) {
    setState(() {
      _activeInfoPanel =
          _activeInfoPanel == view ? _InfoPanelView.macros : view;
    });
    unawaited(_persistCurrentState());
  }

  void _selectMacro(String macro) {
    if (_selectedMacro == macro) {
      return;
    }
    setState(() {
      _selectedMacro = macro;
    });
    unawaited(_persistCurrentState());
  }

  void _toggleAddMode() {
    setState(() {
      _isAddMode = !_isAddMode;
    });
    unawaited(_persistCurrentState());
  }

  void _handleUserInfoChanged(UserInfoDraft nextDraft) {
    final bool didChangeTargets =
        nextDraft.proteinTarget != _userInfoDraft.proteinTarget ||
            nextDraft.fatTarget != _userInfoDraft.fatTarget ||
            nextDraft.carbTarget != _userInfoDraft.carbTarget;

    setState(() {
      _userInfoDraft = nextDraft;
      // Macro values remain grams regardless of user unit preference.
      _macroTargets['P'] = nextDraft.proteinTarget;
      _macroTargets['F'] = nextDraft.fatTarget;
      _macroTargets['C'] = nextDraft.carbTarget;
    });

    unawaited(
      _persistCurrentStateWithOptions(recordTargetChange: didChangeTargets),
    );
  }

  Future<void> _persistDailyLog({bool recordTargetChange = false}) async {
    final TrackingStorage storage = TrackingStorage.instance;
    final String dateKey =
        TrackingStorage.dateKeyForBoundary(_currentDayBoundary);
    final DailyLog? previous = await storage.loadDailyLog(dateKey);

    final MacroAmount totals = MacroAmount(
      protein: _macroValues['P'] ?? 0,
      fat: _macroValues['F'] ?? 0,
      carbs: _macroValues['C'] ?? 0,
    );

    final MacroAmount currentTarget = MacroAmount(
      protein: _macroTargets['P'] ?? 0,
      fat: _macroTargets['F'] ?? 0,
      carbs: _macroTargets['C'] ?? 0,
    );

    final List<TargetChange> history =
        List<TargetChange>.from(previous?.targetHistory ?? <TargetChange>[]);
    if (recordTargetChange) {
      history.add(
        TargetChange(
          changedAt: DateTime.now(),
          target: currentTarget,
          source: 'user_info_panel',
        ),
      );
    }

    final DailyLog updated = DailyLog(
      dateKey: dateKey,
      timezone: DateTime.now().timeZoneName,
      dayBoundary: _currentDayBoundary,
      totals: totals,
      currentTarget: currentTarget,
      targetHistory: history,
      entries: previous?.entries ?? <MacroEntry>[],
      updatedAt: DateTime.now(),
    );

    await storage.saveDailyLog(updated);
  }

  Map<String, dynamic> _draftToJson(UserInfoDraft draft) {
    return <String, dynamic>{
      'proteinTarget': draft.proteinTarget,
      'fatTarget': draft.fatTarget,
      'carbTarget': draft.carbTarget,
      'proteinTolerance': draft.proteinTolerance.name,
      'fatTolerance': draft.fatTolerance.name,
      'carbTolerance': draft.carbTolerance.name,
      'dayStartHour': draft.dayStartHour,
      'dayStartMinute': draft.dayStartMinute,
      'showPreferences': draft.showPreferences,
      'showMacroTargets': draft.showMacroTargets,
      'showTolerance': draft.showTolerance,
      'macroValueP': _macroValues['P'],
      'macroValueF': _macroValues['F'],
      'macroValueC': _macroValues['C'],
      'macroLockP': _macroLocks['P'],
      'macroLockF': _macroLocks['F'],
      'macroLockC': _macroLocks['C'],
      'selectedMacro': _selectedMacro,
      'isAddMode': _isAddMode,
    };
  }

  UserInfoDraft _draftFromJson(Map<String, dynamic> json) {
    GoalToleranceLevel parseTolerance(String? raw) {
      return GoalToleranceLevel.values.firstWhere(
        (GoalToleranceLevel value) => value.name == raw,
        orElse: () => GoalToleranceLevel.normal,
      );
    }

    return UserInfoDraft(
      proteinTarget: (json['proteinTarget'] as num?)?.toInt() ?? 125,
      fatTarget: (json['fatTarget'] as num?)?.toInt() ?? 55,
      carbTarget: (json['carbTarget'] as num?)?.toInt() ?? 125,
      proteinTolerance: parseTolerance(json['proteinTolerance'] as String?),
      fatTolerance: parseTolerance(json['fatTolerance'] as String?),
      carbTolerance: parseTolerance(json['carbTolerance'] as String?),
      dayStartHour: (json['dayStartHour'] as num?)?.toInt() ?? 0,
      dayStartMinute: (json['dayStartMinute'] as num?)?.toInt() ?? 0,
      showPreferences: json['showPreferences'] as bool? ?? true,
      showMacroTargets: json['showMacroTargets'] as bool? ?? true,
      showTolerance: json['showTolerance'] as bool? ?? true,
    );
  }

  bool get _isInfoOverlayActive => _activeInfoPanel != _InfoPanelView.macros;

  void _handleOverlayTapDown(TapDownDetails details) {
    if (!_isInfoOverlayActive) {
      return;
    }

    final BuildContext? infoPanelContext = _infoPanelKey.currentContext;
    if (infoPanelContext != null) {
      final RenderBox infoPanelBox =
          infoPanelContext.findRenderObject()! as RenderBox;
      final Rect infoPanelBounds =
          infoPanelBox.localToGlobal(Offset.zero) & infoPanelBox.size;

      if (infoPanelBounds.contains(details.globalPosition)) {
        return;
      }
    }

    final BuildContext? quickActionsContext = _quickActionsKey.currentContext;
    if (quickActionsContext != null) {
      final RenderBox quickActionsBox =
          quickActionsContext.findRenderObject()! as RenderBox;
      final Rect quickActionsBounds =
          quickActionsBox.localToGlobal(Offset.zero) & quickActionsBox.size;

      if (quickActionsBounds.contains(details.globalPosition)) {
        return;
      }
    }

    setState(() {
      _activeInfoPanel = _InfoPanelView.macros;
    });
    unawaited(_persistCurrentState());
  }

  Widget _buildInfoPanelContent(int maxTarget) {
    switch (_activeInfoPanel) {
      case _InfoPanelView.shortcutPanel:
        return ShortcutPanel(
          useMetricServings: true,
          onEntryTap: _handleShortcutEntryTap,
        );
      case _InfoPanelView.calendar:
        return CalendarMonthPanel(
          proteinColor: proteinColor,
          fatColor: fatColor,
          carbColor: carbColor,
          proteinGoalTolerance: _computeToleranceGrams(
            _userInfoDraft.proteinTarget,
            _userInfoDraft.proteinTolerance,
          ),
          fatGoalTolerance: _computeToleranceGrams(
            _userInfoDraft.fatTarget,
            _userInfoDraft.fatTolerance,
          ),
          carbGoalTolerance: _computeToleranceGrams(
            _userInfoDraft.carbTarget,
            _userInfoDraft.carbTolerance,
          ),
        );
      case _InfoPanelView.user:
        return UserInfoPanel(
          initialState: _userInfoDraft,
          onChanged: _handleUserInfoChanged,
        );
      case _InfoPanelView.macros:
        return Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _MacroBar(
                    value: _macroValues['P']!,
                    target: _macroTargets['P']!,
                    maxTarget: maxTarget,
                    color: proteinColor,
                    isSelected: _selectedMacro == 'P',
                    isLocked: _macroLocks['P']!,
                    onTap: () => _selectMacro('P'),
                    onLongPress: () => _toggleMacroLock('P'),
                  ),
                  _MacroBar(
                    value: _macroValues['F']!,
                    target: _macroTargets['F']!,
                    maxTarget: maxTarget,
                    color: fatColor,
                    isSelected: _selectedMacro == 'F',
                    isLocked: _macroLocks['F']!,
                    onTap: () => _selectMacro('F'),
                    onLongPress: () => _toggleMacroLock('F'),
                  ),
                  _MacroBar(
                    value: _macroValues['C']!,
                    target: _macroTargets['C']!,
                    maxTarget: maxTarget,
                    color: carbColor,
                    isSelected: _selectedMacro == 'C',
                    isLocked: _macroLocks['C']!,
                    onTap: () => _selectMacro('C'),
                    onLongPress: () => _toggleMacroLock('C'),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        'Protein',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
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
                          color: textPrimary,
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
                          color: textPrimary,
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

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);
    const double contentPadding = 14;
    final bool isInfoOverlayActive = _isInfoOverlayActive;
    final DateTime now = DateTime.now();
    const List<String> weekdayNames = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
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
    final String weekdayLabel = weekdayNames[now.weekday - 1];
    final String monthDayLabel = '${monthNames[now.month - 1]} ${now.day}';
    final String yearLabel = '${now.year}';
    final double dateCutoutWidth = screenSize.width * 0.45;
    final double dateCutoutHeight = screenSize.height * 0.05;
    const double dateCutoutTopGap = 6;
    const double dateCutoutBottomGap = 6;
    final double panelTopInset =
        dateCutoutTopGap + dateCutoutHeight + dateCutoutBottomGap;
    const double dateCutoutTop = dateCutoutTopGap;
    final int maxTarget = _macroTargets.values.reduce((a, b) => a > b ? a : b);

    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: appBgTop,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: appBgBottom,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: appBgBottom,
          resizeToAvoidBottomInset: false,
          body: SafeArea(
            maintainBottomViewPadding: true,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [appBgTop, appBgBottom],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(
                contentPadding,
                0,
                contentPadding,
                contentPadding,
              ),
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapDown: isInfoOverlayActive ? _handleOverlayTapDown : null,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: panelTopInset),
                      child: Column(
                        children: [
                          Expanded(
                            flex: 7,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius:
                                    BorderRadius.circular(panelRadius),
                              ),
                              child: Container(
                                key: _infoPanelKey,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 16,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF1B2A39),
                                      Color(0xFF141F2B)
                                    ],
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(panelRadius),
                                ),
                                child: _buildInfoPanelContent(maxTarget),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(panelRadius),
                              ),
                              width: double.infinity,
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Row(
                                      key: _quickActionsKey,
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        _QuickActionButton(
                                          icon: Icons.menu_book_rounded,
                                          onTap: () => _setInfoPanel(
                                              _InfoPanelView.shortcutPanel),
                                          isSelected: _activeInfoPanel ==
                                              _InfoPanelView.shortcutPanel,
                                          isDimmed: isInfoOverlayActive &&
                                              _activeInfoPanel !=
                                                  _InfoPanelView.shortcutPanel,
                                        ),
                                        const SizedBox(width: 8),
                                        _QuickActionButton(
                                          icon: Icons.calendar_month_rounded,
                                          onTap: () => _setInfoPanel(
                                              _InfoPanelView.calendar),
                                          isSelected: _activeInfoPanel ==
                                              _InfoPanelView.calendar,
                                          isDimmed: isInfoOverlayActive &&
                                              _activeInfoPanel !=
                                                  _InfoPanelView.calendar,
                                        ),
                                        const SizedBox(width: 8),
                                        _QuickActionButton(
                                          icon: Icons.person_rounded,
                                          onTap: () => _setInfoPanel(
                                              _InfoPanelView.user),
                                          isSelected: _activeInfoPanel ==
                                              _InfoPanelView.user,
                                          isDimmed: isInfoOverlayActive &&
                                              _activeInfoPanel !=
                                                  _InfoPanelView.user,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Spacer(),
                                  AnimatedOpacity(
                                    duration: const Duration(milliseconds: 180),
                                    curve: Curves.easeOut,
                                    opacity: isInfoOverlayActive ? 0.35 : 1,
                                    child: IgnorePointer(
                                      ignoring: isInfoOverlayActive,
                                      child: SizedBox(
                                        height: 78,
                                        width: double.infinity,
                                        child: _ValueControlStrip(
                                          increments: _increments,
                                          isAddMode: _isAddMode,
                                          onIncrementTap: _applyIncrement,
                                          onToggleTap: _toggleAddMode,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: dateCutoutTop,
                      left: 0,
                      right: 0,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        opacity: isInfoOverlayActive ? 0.5 : 1,
                        child: Center(
                          child: SizedBox(
                            width: dateCutoutWidth,
                            height: dateCutoutHeight,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0xFF172331),
                                borderRadius: BorderRadius.circular(
                                  dateCutoutHeight / 2,
                                ),
                                border: Border.all(
                                  color: const Color(0xFF3A4E62),
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          monthDayLabel,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: textPrimary,
                                            letterSpacing: 0.1,
                                          ),
                                        ),
                                        const _DateSeparatorDot(),
                                        Text(
                                          weekdayLabel,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: textPrimary,
                                            letterSpacing: 0.15,
                                          ),
                                        ),
                                        const _DateSeparatorDot(),
                                        Text(
                                          yearLabel,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: textPrimary,
                                            letterSpacing: 0.1,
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
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
  }
}

class _DateSeparatorDot extends StatelessWidget {
  const _DateSeparatorDot();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Icon(
        Icons.circle,
        size: 5,
        color: _MacroHomePageState.textPrimary,
      ),
    );
  }
}

class _MacroBar extends StatefulWidget {
  const _MacroBar({
    required this.value,
    required this.target,
    required this.maxTarget,
    required this.color,
    required this.isSelected,
    required this.isLocked,
    required this.onTap,
    required this.onLongPress,
  });

  final int value;
  final int target;
  final int maxTarget;
  final Color color;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  State<_MacroBar> createState() => _MacroBarState();
}

class _MacroBarState extends State<_MacroBar>
    with SingleTickerProviderStateMixin {
  static const Duration _lockHoldDuration = kLongPressTimeout;
  static const Duration _holdPreviewDelay = Duration(milliseconds: 140);

  late final AnimationController _holdController;
  late final Animation<double> _holdProgress;
  Timer? _holdPreviewTimer;
  bool _holdActionTriggered = false;
  bool _longPressRecognized = false;

  @override
  void initState() {
    super.initState();
    _holdController = AnimationController(
      vsync: this,
      duration: _lockHoldDuration,
    );
    _holdProgress = CurvedAnimation(
      parent: _holdController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _holdPreviewTimer?.cancel();
    _holdController.dispose();
    super.dispose();
  }

  void _handlePressDown(TapDownDetails _) {
    _holdActionTriggered = false;
    _longPressRecognized = false;
    _holdPreviewTimer?.cancel();
    _holdController.value = 0;
    _holdPreviewTimer = Timer(_holdPreviewDelay, () {
      if (!mounted || _holdActionTriggered) {
        return;
      }
      _holdController.forward(from: 0);
    });
  }

  void _handleLongPressStart(LongPressStartDetails _) {
    _longPressRecognized = true;
  }

  void _handleLongPress() {
    _holdActionTriggered = true;
    _holdPreviewTimer?.cancel();
    widget.onLongPress();
    // Keep one-way feedback visible briefly, then clear without reverse motion.
    Future<void>.delayed(const Duration(milliseconds: 140), () {
      if (!mounted) {
        return;
      }
      _holdController.value = 0;
    });
  }

  void _handleLongPressEnd(LongPressEndDetails _) {
    _longPressRecognized = false;
    _holdPreviewTimer?.cancel();
    if (!_holdActionTriggered) {
      _holdController.value = 0;
    }
  }

  void _handleLongPressCancel() {
    _longPressRecognized = false;
    _holdPreviewTimer?.cancel();
    if (!_holdActionTriggered) {
      _holdController.value = 0;
    }
  }

  void _handleTapUp(TapUpDetails _) {
    _holdPreviewTimer?.cancel();
    if (!_holdActionTriggered) {
      _holdController.value = 0;
    }
  }

  void _handleTapCancel() {
    _holdPreviewTimer?.cancel();
    if (_longPressRecognized) {
      return;
    }
    if (!_holdActionTriggered) {
      _holdController.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    const double capHeight = 26;
    const double highlightInset = 8;
    final double ratio = widget.target <= 0 ? 0 : widget.value / widget.target;
    final double cappedRatio = ratio.clamp(0, 1).toDouble();
    final double tubeHeightFactor =
        (widget.maxTarget <= 0 ? 0.0 : widget.target / widget.maxTarget)
            .clamp(0.0, 1.0)
            .toDouble();
    final int targetDelta = widget.value - widget.target;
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
    const Color holdFeedbackColor = Color(0x33D0D9E2);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: _handlePressDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onLongPressStart: _handleLongPressStart,
        onLongPress: _handleLongPress,
        onLongPressEnd: _handleLongPressEnd,
        onLongPressCancel: _handleLongPressCancel,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            widthFactor: 0.7,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double availableBodyHeight =
                    (constraints.maxHeight - (capHeight * 2) - highlightInset)
                        .clamp(0.0, double.infinity);
                final double bodyHeight =
                    availableBodyHeight * tubeHeightFactor;
                final double totalHeight =
                    bodyHeight + (capHeight * 2) + highlightInset;

                return Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    height: totalHeight,
                    child: AnimatedScale(
                      scale: 1.0,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.bottomCenter,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 160),
                        opacity: widget.isLocked ? 0.78 : 1,
                        child: Stack(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOutCubic,
                              decoration: BoxDecoration(
                                color: widget.isSelected
                                    ? _MacroHomePageState.selectedHighlightColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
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
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(8),
                                        ),
                                      ),
                                      child: DecoratedBox(
                                        position: DecorationPosition.foreground,
                                        decoration: const BoxDecoration(
                                          border: Border(
                                            top: BorderSide(
                                              color: capBorderColor,
                                              width: 3,
                                            ),
                                            left: BorderSide(
                                              color: capBorderColor,
                                              width: 3,
                                            ),
                                            right: BorderSide(
                                              color: capBorderColor,
                                              width: 3,
                                            ),
                                            bottom: BorderSide(
                                              color: capBorderColor,
                                              width: 3,
                                            ),
                                          ),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(6),
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 220,
                                                ),
                                                curve: Curves.easeOut,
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
                                                    fontSize: 14,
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
                                                        color: Color(
                                                          0x26FFFFFF,
                                                        ),
                                                      ),
                                                    ),
                                                    Align(
                                                      alignment: Alignment
                                                          .bottomCenter,
                                                      child:
                                                          AnimatedFractionallySizedBox(
                                                        duration:
                                                            const Duration(
                                                          milliseconds: 260,
                                                        ),
                                                        curve:
                                                            Curves.easeOutCubic,
                                                        heightFactor:
                                                            cappedRatio,
                                                        widthFactor: 1,
                                                        child: DecoratedBox(
                                                          decoration:
                                                              BoxDecoration(
                                                            gradient:
                                                                LinearGradient(
                                                              begin: Alignment
                                                                  .topCenter,
                                                              end: Alignment
                                                                  .bottomCenter,
                                                              colors: [
                                                                widget.color
                                                                    .withValues(
                                                                  alpha: 0.72,
                                                                ),
                                                                widget.color,
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    CustomPaint(
                                                      painter:
                                                          _TubeGraduationPainter(
                                                        target: widget.target,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 220,
                                                ),
                                                curve: Curves.easeOut,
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
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      '${widget.value}',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        letterSpacing: 0.25,
                                                        color: capTextColor,
                                                      ),
                                                    ),
                                                    if (widget.isLocked) ...[
                                                      const SizedBox(width: 6),
                                                      const Icon(
                                                        Icons.lock,
                                                        size: 14,
                                                        color:
                                                            Color(0xFFD8E5F2),
                                                      ),
                                                    ],
                                                  ],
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
                            Positioned.fill(
                              child: IgnorePointer(
                                child: AnimatedBuilder(
                                  animation: _holdProgress,
                                  builder:
                                      (BuildContext context, Widget? child) {
                                    final double progress = _holdProgress.value;
                                    if (progress <= 0) {
                                      return const SizedBox.shrink();
                                    }
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: FractionallySizedBox(
                                          heightFactor: progress,
                                          widthFactor: 1,
                                          child: const DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: holdFeedbackColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TubeGraduationPainter extends CustomPainter {
  const _TubeGraduationPainter({required this.target});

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

      final double tickLength;
      if (gram % 10 == 0) {
        tickLength = size.width;
      } else {
        tickLength = size.width * 0.5;
      }

      canvas.drawLine(
        Offset(0, y),
        Offset(tickLength, y),
        tickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TubeGraduationPainter oldDelegate) {
    return oldDelegate.target != target;
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.onTap,
    this.isSelected = false,
    this.isDimmed = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isDimmed;

  @override
  Widget build(BuildContext context) {
    final List<Color> buttonGradient = isSelected
        ? const <Color>[Color(0xFF64AEE3), Color(0xFF3A78A6)]
        : const <Color>[
            Color(0xFF3D7EA8),
            _MacroHomePageState.controlButtonColor
          ];

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      opacity: isDimmed ? 0.35 : 1,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        scale: isSelected ? 1.06 : 1,
        child: SizedBox(
          width: 48,
          height: 48,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: isSelected
                  ? const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x705BA9E8),
                        blurRadius: 8,
                        spreadRadius: 0,
                      ),
                      BoxShadow(
                        color: Color(0x225BA9E8),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Center(
              child: SizedBox(
                width: 44,
                height: 44,
                child: ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _MacroHomePageState.controlButtonColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    animationDuration: const Duration(milliseconds: 140),
                    side: BorderSide.none,
                    shape: const CircleBorder(),
                    padding: EdgeInsets.zero,
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: buttonGradient,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF93D0FF)
                            : _MacroHomePageState.controlButtonBorder,
                        width: isSelected ? 2.8 : 2,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ValueControlStrip extends StatelessWidget {
  const _ValueControlStrip({
    required this.increments,
    required this.isAddMode,
    required this.onIncrementTap,
    required this.onToggleTap,
  });

  final List<int> increments;
  final bool isAddMode;
  final ValueChanged<int> onIncrementTap;
  final VoidCallback onToggleTap;

  @override
  Widget build(BuildContext context) {
    final Color stripColor = isAddMode
        ? _MacroHomePageState.addModeColor
        : _MacroHomePageState.subtractModeColor;
    final Color stripBorderColor = isAddMode
        ? _MacroHomePageState.addModeBorder
        : _MacroHomePageState.subtractModeBorder;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double baseHeight = constraints.maxHeight.clamp(58.0, 78.0);
        final double horizontalPadding =
            (baseHeight * 0.08).clamp(3.0, 6.0).toDouble();
        const double verticalPadding = 6;
        final double circleGap =
            (baseHeight * 0.055).clamp(2.0, 5.0).toDouble();
        final double circleDiameter =
            (baseHeight - (verticalPadding * 2)).clamp(46.0, 76.0).toDouble();
        final double toggleAreaWidth =
            (circleDiameter * 1.05).clamp(48.0, 78.0);

        final double circleFontSize =
            (circleDiameter * 0.5).clamp(20.0, 56.0).toDouble();
        final double toggleFontSize =
            (circleDiameter * 0.9).clamp(26.0, 74.0).toDouble();

        final Widget strip = DecoratedBox(
          decoration: BoxDecoration(
            color: stripColor,
            borderRadius: BorderRadius.circular(baseHeight / 2),
            border: Border.all(
              color: stripBorderColor,
              width: 2,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < increments.length; i++) ...[
                  _ValueCircleButton(
                    label: '${increments[i]}',
                    diameter: circleDiameter,
                    fontSize: circleFontSize,
                    onTap: () => onIncrementTap(increments[i]),
                  ),
                  SizedBox(width: circleGap),
                ],
                SizedBox(
                  width: toggleAreaWidth,
                  height: circleDiameter,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(circleDiameter / 2),
                      onTap: onToggleTap,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            circleDiameter / 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            circleDiameter / 2,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              const Row(
                                children: <Widget>[
                                  Expanded(
                                    child: ColoredBox(
                                      color: _MacroHomePageState.addModeColor,
                                    ),
                                  ),
                                  Expanded(
                                    child: ColoredBox(
                                      color:
                                          _MacroHomePageState.subtractModeColor,
                                    ),
                                  ),
                                ],
                              ),
                              Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    _ToggleSymbolBadge(
                                      label: '+',
                                      backgroundColor:
                                          _MacroHomePageState.addModeColor,
                                      fontSize: toggleFontSize * 0.5,
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: toggleFontSize * 0.02,
                                      ),
                                      child: Text(
                                        '/',
                                        style: TextStyle(
                                          fontSize: toggleFontSize * 0.56,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          height: 0.95,
                                        ),
                                      ),
                                    ),
                                    _ToggleSymbolBadge(
                                      label: '-',
                                      backgroundColor:
                                          _MacroHomePageState.subtractModeColor,
                                      fontSize: toggleFontSize * 0.5,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: strip,
          ),
        );
      },
    );
  }
}

class _ToggleSymbolBadge extends StatelessWidget {
  const _ToggleSymbolBadge({
    required this.label,
    required this.backgroundColor,
    required this.fontSize,
  });

  final String label;
  final Color backgroundColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 0.18,
        vertical: fontSize * 0.08,
      ),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          height: 0.95,
        ),
      ),
    );
  }
}

class _ValueCircleButton extends StatelessWidget {
  const _ValueCircleButton({
    required this.label,
    required this.diameter,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final double diameter;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: diameter,
      height: diameter,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFBFD0E2),
                width: (diameter * 0.045).clamp(2.0, 3.2),
              ),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// MACRO TRACKER APP — ON HOLD
// =============================================================================
// The code below is the original MacroTarget app entry point. It is commented
// out so it can be picked back up later without losing any work.
//
// To restore it:
//   1. Delete (or move) the MyApp / MyHomePage classes above.
//   2. Uncomment everything below.
//   3. Ensure pubspec.yaml still has the hive_flutter dependency.
// =============================================================================

/*
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'constants/colors.dart';
import 'screens/introduction_screen.dart';
import 'screens/developer_bottom_navbar.dart';
import 'dart:math';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  runApp(MacroTargetApp());
}

class MacroTargetApp extends StatelessWidget {
  MacroTargetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _scaffoldMessengerKey,
      title: 'MacroTarget',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.foreground,
          secondary: AppColors.foregroundLowLight,
          surface: AppColors.backgroundHighlight,
          onSurface: AppColors.text,
          onPrimary: AppColors.text,
          onSecondary: AppColors.text,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.foreground,
          foregroundColor: AppColors.text,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.text),
          bodyMedium: TextStyle(color: AppColors.text),
        ),
        useMaterial3: true,
      ),
      // The builder wraps every route in the dev toolbar (DeveloperBottomNavBar),
      // which provides reset-app and generate-random-data buttons during development.
      builder: (context, child) {
        return ColoredBox(
          color: AppColors.background,
          child: Column(
            children: [
              Expanded(child: child ?? const SizedBox.shrink()),
              DeveloperBottomNavBar(
                onResetApp: () {
                  _resetApp();
                },
                onGenerateRandomData: () {
                  _generateRandomUserData();
                },
              ),
            ],
          ),
        );
      },
      home: const IntroductionPage(),
    );
  }

  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _random = Random();

  // Shows a temporary snack-bar message from outside the widget tree.
  void _showDevMessage(String message) {
    _scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Clears all Hive storage and navigates back to the introduction / onboarding page.
  Future<void> _resetApp() async {
    final box = await Hive.openBox('app');
    await box.clear();
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const IntroductionPage()),
      (_) => false,
    );
    _showDevMessage('App reset');
  }

  // Writes a randomised user profile to Hive so screens can be tested
  // without manually filling out the onboarding flow every time.
  Future<void> _generateRandomUserData() async {
    final box = await Hive.openBox('app');
    final genders = ['male', 'female', 'other'];
    final resetTimes = ['12:00 AM', '1:00 AM', '2:00 AM', '3:00 AM', '4:00 AM'];

    await box.put('user_profile', {
      'age': 18 + _random.nextInt(43),
      'gender': genders[_random.nextInt(genders.length)],
      'weightValue': double.parse(
          (55 + _random.nextInt(45) + _random.nextDouble()).toStringAsFixed(1)),
      'weightUnit': 'kg',
      'heightValue': double.parse(
          (150 + _random.nextInt(40) + _random.nextDouble())
              .toStringAsFixed(1)),
      'heightUnit': 'cm',
      'bodyFatPercent': double.parse(
          (10 + _random.nextInt(20) + _random.nextDouble()).toStringAsFixed(1)),
      'leanMuscleMass': double.parse(
          (40 + _random.nextInt(35) + _random.nextDouble()).toStringAsFixed(1)),
      'waistValue': double.parse(
          (70 + _random.nextInt(25) + _random.nextDouble()).toStringAsFixed(1)),
      'waistUnit': 'cm',
      'useWaistPath': false,
      'waistLessAccurateConfirmed': false,
      'dayBoundaryTime': resetTimes[_random.nextInt(resetTimes.length)],
      'onboardingCompleted': true,
      'updatedAt': DateTime.now().toIso8601String(),
    });

    _showDevMessage('Random user data saved');
  }
}
*/
