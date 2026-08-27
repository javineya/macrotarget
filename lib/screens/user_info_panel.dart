import 'package:flutter/material.dart';

enum GoalToleranceLevel {
  strict,
  normal,
  loose,
}

class UserInfoDraft {
  const UserInfoDraft({
    required this.proteinTarget,
    required this.fatTarget,
    required this.carbTarget,
    required this.proteinTolerance,
    required this.fatTolerance,
    required this.carbTolerance,
    required this.dayStartHour,
    required this.dayStartMinute,
    required this.showPreferences,
    required this.showMacroTargets,
    required this.showTolerance,
  });

  const UserInfoDraft.defaults()
      : proteinTarget = 125,
        fatTarget = 55,
        carbTarget = 125,
        proteinTolerance = GoalToleranceLevel.normal,
        fatTolerance = GoalToleranceLevel.normal,
        carbTolerance = GoalToleranceLevel.normal,
        dayStartHour = 0,
        dayStartMinute = 0,
        showPreferences = true,
        showMacroTargets = true,
        showTolerance = true;

  final int proteinTarget;
  final int fatTarget;
  final int carbTarget;
  final GoalToleranceLevel proteinTolerance;
  final GoalToleranceLevel fatTolerance;
  final GoalToleranceLevel carbTolerance;
  final int dayStartHour;
  final int dayStartMinute;
  final bool showPreferences;
  final bool showMacroTargets;
  final bool showTolerance;

  UserInfoDraft copyWith({
    int? proteinTarget,
    int? fatTarget,
    int? carbTarget,
    GoalToleranceLevel? proteinTolerance,
    GoalToleranceLevel? fatTolerance,
    GoalToleranceLevel? carbTolerance,
    int? dayStartHour,
    int? dayStartMinute,
    bool? showPreferences,
    bool? showMacroTargets,
    bool? showTolerance,
  }) {
    return UserInfoDraft(
      proteinTarget: proteinTarget ?? this.proteinTarget,
      fatTarget: fatTarget ?? this.fatTarget,
      carbTarget: carbTarget ?? this.carbTarget,
      proteinTolerance: proteinTolerance ?? this.proteinTolerance,
      fatTolerance: fatTolerance ?? this.fatTolerance,
      carbTolerance: carbTolerance ?? this.carbTolerance,
      dayStartHour: dayStartHour ?? this.dayStartHour,
      dayStartMinute: dayStartMinute ?? this.dayStartMinute,
      showPreferences: showPreferences ?? this.showPreferences,
      showMacroTargets: showMacroTargets ?? this.showMacroTargets,
      showTolerance: showTolerance ?? this.showTolerance,
    );
  }
}

class UserInfoPanel extends StatefulWidget {
  const UserInfoPanel({
    super.key,
    required this.initialState,
    required this.onChanged,
  });

  final UserInfoDraft initialState;
  final ValueChanged<UserInfoDraft> onChanged;

  @override
  State<UserInfoPanel> createState() => _UserInfoPanelState();
}

class _UserInfoPanelState extends State<UserInfoPanel> {
  bool _showPreferences = true;
  bool _showMacroTargets = true;
  bool _showTolerance = true;

  late int _proteinTarget;
  late int _fatTarget;
  late int _carbTarget;
  late GoalToleranceLevel _proteinTolerance;
  late GoalToleranceLevel _fatTolerance;
  late GoalToleranceLevel _carbTolerance;
  late int _dayStartHour;
  late int _dayStartMinute;

  @override
  void initState() {
    super.initState();
    _hydrateFrom(widget.initialState);
  }

  void _hydrateFrom(UserInfoDraft data) {
    _proteinTarget = data.proteinTarget;
    _fatTarget = data.fatTarget;
    _carbTarget = data.carbTarget;
    _proteinTolerance = data.proteinTolerance;
    _fatTolerance = data.fatTolerance;
    _carbTolerance = data.carbTolerance;
    _dayStartHour = data.dayStartHour;
    _dayStartMinute = data.dayStartMinute;
    _showPreferences = data.showPreferences;
    _showMacroTargets = data.showMacroTargets;
    _showTolerance = data.showTolerance;
  }

  void _emitChange() {
    widget.onChanged(
      UserInfoDraft(
        proteinTarget: _proteinTarget,
        fatTarget: _fatTarget,
        carbTarget: _carbTarget,
        proteinTolerance: _proteinTolerance,
        fatTolerance: _fatTolerance,
        carbTolerance: _carbTolerance,
        dayStartHour: _dayStartHour,
        dayStartMinute: _dayStartMinute,
        showPreferences: _showPreferences,
        showMacroTargets: _showMacroTargets,
        showTolerance: _showTolerance,
      ),
    );
  }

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

  String _toleranceText(int target, GoalToleranceLevel level) {
    final int grams = _computeToleranceGrams(target, level);
    return '± $grams';
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: 'Preferences',
            isExpanded: _showPreferences,
            onTap: () {
              setState(() => _showPreferences = !_showPreferences);
              _emitChange();
            },
          ),
          if (_showPreferences) ...[
            const SizedBox(height: 10),
            _InputCard(
              label: 'day start',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _NumberSelector(
                    value: _dayStartHour,
                    values: List<int>.generate(24, (int i) => i),
                    suffix: '',
                    padTo2Digits: true,
                    onChanged: (int value) {
                      setState(() => _dayStartHour = value);
                      _emitChange();
                    },
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      ':',
                      style: TextStyle(
                        color: Color(0xFFE7EEF6),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _NumberSelector(
                    value: _dayStartMinute,
                    values: List<int>.generate(60, (int i) => i),
                    suffix: '',
                    padTo2Digits: true,
                    onChanged: (int value) {
                      setState(() => _dayStartMinute = value);
                      _emitChange();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          _SectionHeader(
            title: 'Macro Targets',
            isExpanded: _showMacroTargets,
            onTap: () {
              setState(() => _showMacroTargets = !_showMacroTargets);
              _emitChange();
            },
          ),
          if (_showMacroTargets) ...[
            const SizedBox(height: 10),
            _InputCard(
              label: 'P',
              child: _NumberSelector(
                value: _proteinTarget,
                values: List<int>.generate(61, (int i) => 50 + (i * 5)),
                suffix: 'g',
                onChanged: (int value) {
                  setState(() => _proteinTarget = value);
                  _emitChange();
                },
              ),
            ),
            const SizedBox(height: 8),
            _InputCard(
              label: 'F',
              child: _NumberSelector(
                value: _fatTarget,
                values: List<int>.generate(33, (int i) => 20 + (i * 5)),
                suffix: 'g',
                onChanged: (int value) {
                  setState(() => _fatTarget = value);
                  _emitChange();
                },
              ),
            ),
            const SizedBox(height: 8),
            _InputCard(
              label: 'C',
              child: _NumberSelector(
                value: _carbTarget,
                values: List<int>.generate(71, (int i) => 50 + (i * 5)),
                suffix: 'g',
                onChanged: (int value) {
                  setState(() => _carbTarget = value);
                  _emitChange();
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
          _SectionHeader(
            title: 'Daily Goal Tolerance',
            isExpanded: _showTolerance,
            onTap: () {
              setState(() => _showTolerance = !_showTolerance);
              _emitChange();
            },
          ),
          if (_showTolerance) ...[
            const SizedBox(height: 10),
            _InputCard(
              label: 'P',
              labelWidth: 18,
              labelSpacing: 4,
              child: _ToleranceSelector(
                value: _proteinTolerance,
                helperText: _toleranceText(_proteinTarget, _proteinTolerance),
                onChanged: (GoalToleranceLevel value) {
                  setState(() => _proteinTolerance = value);
                  _emitChange();
                },
              ),
            ),
            const SizedBox(height: 8),
            _InputCard(
              label: 'F',
              labelWidth: 18,
              labelSpacing: 4,
              child: _ToleranceSelector(
                value: _fatTolerance,
                helperText: _toleranceText(_fatTarget, _fatTolerance),
                onChanged: (GoalToleranceLevel value) {
                  setState(() => _fatTolerance = value);
                  _emitChange();
                },
              ),
            ),
            const SizedBox(height: 8),
            _InputCard(
              label: 'C',
              labelWidth: 18,
              labelSpacing: 4,
              child: _ToleranceSelector(
                value: _carbTolerance,
                helperText: _toleranceText(_carbTarget, _carbTolerance),
                onChanged: (GoalToleranceLevel value) {
                  setState(() => _carbTolerance = value);
                  _emitChange();
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ToleranceSelector extends StatelessWidget {
  const _ToleranceSelector({
    required this.value,
    required this.helperText,
    required this.onChanged,
  });

  final GoalToleranceLevel value;
  final String helperText;
  final ValueChanged<GoalToleranceLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 180),
            child: SegmentedButton<GoalToleranceLevel>(
              showSelectedIcon: false,
              segments: const <ButtonSegment<GoalToleranceLevel>>[
                ButtonSegment<GoalToleranceLevel>(
                  value: GoalToleranceLevel.strict,
                  label: Text('low', softWrap: false),
                ),
                ButtonSegment<GoalToleranceLevel>(
                  value: GoalToleranceLevel.normal,
                  label: Text('mid', softWrap: false),
                ),
                ButtonSegment<GoalToleranceLevel>(
                  value: GoalToleranceLevel.loose,
                  label: Text('high', softWrap: false),
                ),
              ],
              selected: <GoalToleranceLevel>{value},
              onSelectionChanged: (Set<GoalToleranceLevel> selection) {
                onChanged(selection.first);
              },
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const WidgetStatePropertyAll<TextStyle>(
                  TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                padding: const WidgetStatePropertyAll<EdgeInsets>(
                  EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
                foregroundColor: WidgetStateProperty.resolveWith<Color>(
                  (Set<WidgetState> states) {
                    if (states.contains(WidgetState.selected)) {
                      return const Color(0xFFFFFFFF);
                    }
                    return const Color(0xFFE7EEF6);
                  },
                ),
                backgroundColor: WidgetStateProperty.resolveWith<Color>(
                  (Set<WidgetState> states) {
                    if (states.contains(WidgetState.selected)) {
                      return const Color(0xFF2A6C96);
                    }
                    return const Color(0xFF1B2A39);
                  },
                ),
                side: WidgetStateProperty.resolveWith<BorderSide>(
                  (Set<WidgetState> states) {
                    if (states.contains(WidgetState.selected)) {
                      return const BorderSide(
                          color: Color(0xFF4A90C2), width: 1);
                    }
                    return const BorderSide(color: Color(0xFF2C4459), width: 1);
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              helperText,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF9DB4CA),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.isExpanded,
    required this.onTap,
  });

  final String title;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFFE7EEF6),
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
            const Spacer(),
            Icon(
              isExpanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: const Color(0xFF9DB4CA),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  const _InputCard({
    required this.label,
    required this.child,
    this.labelWidth = 84,
    this.labelSpacing = 8,
  });

  final String label;
  final Widget child;
  final double labelWidth;
  final double labelSpacing;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF1C2D3D),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF2C4459),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: labelWidth,
              child: Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFE7EEF6),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
              ),
            ),
            SizedBox(width: labelSpacing),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberSelector extends StatelessWidget {
  const _NumberSelector({
    required this.value,
    required this.values,
    required this.suffix,
    this.padTo2Digits = false,
    required this.onChanged,
  });

  final int value;
  final List<int> values;
  final String suffix;
  final bool padTo2Digits;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: value,
        dropdownColor: const Color(0xFF172331),
        iconEnabledColor: const Color(0xFFE7EEF6),
        style: const TextStyle(
          color: Color(0xFFE7EEF6),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        items: values.map(
          (int item) {
            final String label =
                padTo2Digits ? item.toString().padLeft(2, '0') : '$item';
            return DropdownMenuItem<int>(
              value: item,
              child: Text(
                suffix.isEmpty ? label : '$label $suffix',
              ),
            );
          },
        ).toList(),
        onChanged: (int? nextValue) {
          if (nextValue != null) {
            onChanged(nextValue);
          }
        },
      ),
    );
  }
}
