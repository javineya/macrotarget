import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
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
        colorScheme: const ColorScheme.light(
          primary: _MacroHomePageState.controlButtonColor,
          secondary: _MacroHomePageState.proteinColor,
          surface: _MacroHomePageState.panelColor,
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

class _MacroHomePageState extends State<MacroHomePage> {
  static const Color appBgTop = Color(0xFFF1F4F8);
  static const Color appBgBottom = Color(0xFFE0E8F0);
  static const Color panelColor = Color(0xFFF7F9FC);
  static const Color proteinColor = Color(0xFF2B86A8);
  static const Color fatColor = Color(0xFFD4A437);
  static const Color carbColor = Color(0xFFC75757);
  static const Color controlButtonColor = Color(0xFF245F8A);
  static const Color controlButtonBorder = Color(0xFF1B4664);
  static const Color selectedHighlightColor = Color(0xFF8CCEFF);
  static const Color textPrimary = Color(0xFF1E2A36);

  static const double panelRadius = 22;
  static const double controlRadius = 14;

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

  final List<int> _increments = <int>[1, 5, 10, 25];
  String _selectedMacro = 'P';
  bool _isAddMode = true;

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
  }

  void _toggleMacroLock(String macro) {
    setState(() {
      _macroLocks[macro] = !(_macroLocks[macro] ?? false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final int maxTarget = _macroTargets.values.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [appBgTop, appBgBottom],
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Expanded(
                flex: 6,
                child: Container(
                  decoration: BoxDecoration(
                    color: panelColor,
                    borderRadius: BorderRadius.circular(panelRadius),
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFD9E3EF), Color(0xFFC6D3E2)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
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
                          onLongPress: () => _toggleMacroLock('P'),
                        ),
                        _MacroBar(
                          value: _macroValues['F']!,
                          target: _macroTargets['F']!,
                          maxTarget: maxTarget,
                          color: fatColor,
                          isSelected: _selectedMacro == 'F',
                          isLocked: _macroLocks['F']!,
                          onLongPress: () => _toggleMacroLock('F'),
                        ),
                        _MacroBar(
                          value: _macroValues['C']!,
                          target: _macroTargets['C']!,
                          maxTarget: maxTarget,
                          color: carbColor,
                          isSelected: _selectedMacro == 'C',
                          isLocked: _macroLocks['C']!,
                          onLongPress: () => _toggleMacroLock('C'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 5,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(panelRadius),
                  ),
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SizedBox(
                        height: 50,
                        width: double.infinity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _MacroSelectButton(
                              label: 'P',
                              isSelected: _selectedMacro == 'P',
                              isLocked: _macroLocks['P']!,
                              shakeNonce: _lockShakeNonce['P']!,
                              onTap: () => setState(() => _selectedMacro = 'P'),
                              onLongPress: () => _toggleMacroLock('P'),
                            ),
                            const SizedBox(width: 18),
                            _MacroSelectButton(
                              label: 'F',
                              isSelected: _selectedMacro == 'F',
                              isLocked: _macroLocks['F']!,
                              shakeNonce: _lockShakeNonce['F']!,
                              onTap: () => setState(() => _selectedMacro = 'F'),
                              onLongPress: () => _toggleMacroLock('F'),
                            ),
                            const SizedBox(width: 18),
                            _MacroSelectButton(
                              label: 'C',
                              isSelected: _selectedMacro == 'C',
                              isLocked: _macroLocks['C']!,
                              shakeNonce: _lockShakeNonce['C']!,
                              onTap: () => setState(() => _selectedMacro = 'C'),
                              onLongPress: () => _toggleMacroLock('C'),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 72,
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final entry
                                    in _increments.asMap().entries) ...[
                                  _IncrementButton(
                                    label: '${entry.value}',
                                    onTap: () => _applyIncrement(entry.value),
                                  ),
                                  if (entry.key != _increments.length - 1)
                                    const SizedBox(width: 4),
                                ],
                              ],
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: _AddSubtractToggleButton(
                                isAddMode: _isAddMode,
                                onTap: () =>
                                    setState(() => _isAddMode = !_isAddMode),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  const _MacroBar({
    required this.value,
    required this.target,
    required this.maxTarget,
    required this.color,
    required this.isSelected,
    required this.isLocked,
    required this.onLongPress,
  });

  final int value;
  final int target;
  final int maxTarget;
  final Color color;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    const double capHeight = 26;
    const double highlightInset = 8;
    final double ratio = target <= 0 ? 0 : value / target;
    final double cappedRatio = ratio.clamp(0, 1).toDouble();
    final double tubeHeightFactor =
        (maxTarget <= 0 ? 0.0 : target / maxTarget).clamp(0.0, 1.0).toDouble();
    final int targetDelta = value - target;
    final bool isOverTarget = targetDelta > 0;
    final bool isInGoalBand = targetDelta.abs() <= 3;
    final bool isOvershotBeyondBand = targetDelta > 3;
    final String targetDeltaLabel =
        isOverTarget ? '+$targetDelta' : '$targetDelta';
    final Color capFillColor = isInGoalBand
        ? const Color(0xFFBEE9C0)
        : isOvershotBeyondBand
            ? const Color(0xFFF7D2D2)
            : Colors.transparent;
    const Color capBorderColor = Color(0xFF2B2B2B);
    final Color capTextColor = isInGoalBand
        ? const Color(0xFF1F5A24)
        : isOvershotBeyondBand
            ? const Color(0xFF7B1E1E)
            : const Color(0xFF2B2B2B);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: onLongPress,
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
                      scale: isSelected ? 1.0 : 0.95,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.bottomCenter,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 160),
                        opacity: isLocked ? 0.78 : 1,
                        child: Stack(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOutCubic,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? _MacroHomePageState.selectedHighlightColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF7F9FC),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: DecoratedBox(
                                      decoration: const BoxDecoration(
                                        color: Color(0x12000000),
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
                                                                color
                                                                    .withValues(
                                                                  alpha: 0.72,
                                                                ),
                                                                color,
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    CustomPaint(
                                                      painter:
                                                          _TubeGraduationPainter(
                                                        target: target,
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
                                                      '$value',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        letterSpacing: 0.25,
                                                        color: capTextColor,
                                                      ),
                                                    ),
                                                    if (isLocked) ...[
                                                      const SizedBox(width: 6),
                                                      const Icon(
                                                        Icons.lock,
                                                        size: 14,
                                                        color: Color(
                                                          0xFF1D2A33,
                                                        ),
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
      ..color = const Color(0xCC1D2A33)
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

class _MacroSelectButton extends StatefulWidget {
  const _MacroSelectButton({
    required this.label,
    required this.isSelected,
    required this.isLocked,
    required this.shakeNonce,
    required this.onTap,
    required this.onLongPress,
  });

  final String label;
  final bool isSelected;
  final bool isLocked;
  final int shakeNonce;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  State<_MacroSelectButton> createState() => _MacroSelectButtonState();
}

class _MacroSelectButtonState extends State<_MacroSelectButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void didUpdateWidget(covariant _MacroSelectButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeNonce != oldWidget.shakeNonce && widget.isLocked) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> buttonGradient = widget.isLocked
        ? const [Color(0xFF95A2B1), Color(0xFF7F8D9D)]
        : (widget.isSelected
            ? const [Color(0xFFE7F2FF), Color(0xFFBCD9F8)]
            : const [
                Color(0xFF3D7EA8),
                _MacroHomePageState.controlButtonColor,
              ]);

    return AnimatedBuilder(
      animation: _shakeController,
      child: SizedBox(
        width: 50,
        height: 50,
        child: ElevatedButton(
          onPressed: widget.onTap,
          onLongPress: widget.onLongPress,
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.isSelected
                ? _MacroHomePageState.selectedHighlightColor
                : _MacroHomePageState.controlButtonColor,
            foregroundColor: _MacroHomePageState.textPrimary,
            elevation: 0,
            animationDuration: const Duration(milliseconds: 160),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(_MacroHomePageState.controlRadius),
            ),
            padding: EdgeInsets.zero,
          ),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: buttonGradient,
              ),
              borderRadius:
                  BorderRadius.circular(_MacroHomePageState.controlRadius),
              border: Border.all(
                color: widget.isLocked
                    ? const Color(0xFF5A6673)
                    : _MacroHomePageState.controlButtonBorder,
                width: widget.isSelected ? 3 : 2,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 30,
                      color: widget.isSelected
                          ? _MacroHomePageState.controlButtonBorder
                          : Colors.white,
                      fontWeight:
                          widget.isSelected ? FontWeight.w700 : FontWeight.w500,
                      letterSpacing: 0.4,
                      height: 1,
                    ),
                  ),
                ),
                if (widget.isLocked)
                  const Positioned(
                    top: 3,
                    right: 3,
                    child: Icon(
                      Icons.lock,
                      size: 12,
                      color: Color(0xFF1D2A33),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      builder: (BuildContext context, Widget? child) {
        final double t = _shakeController.value;
        final double x =
            math.sin(t * math.pi * 7) * (1 - t) * (widget.isLocked ? 6 : 0);
        return Transform.translate(
          offset: Offset(x, 0),
          child: child,
        );
      },
    );
  }
}

class _IncrementButton extends StatelessWidget {
  const _IncrementButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _MacroHomePageState.controlButtonColor,
          foregroundColor: Colors.white,
          elevation: 0,
          animationDuration: const Duration(milliseconds: 140),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(_MacroHomePageState.controlRadius),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF3D7EA8),
                _MacroHomePageState.controlButtonColor
              ],
            ),
            borderRadius:
                BorderRadius.circular(_MacroHomePageState.controlRadius),
            border: const Border.fromBorderSide(
              BorderSide(
                color: _MacroHomePageState.controlButtonBorder,
                width: 2,
              ),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 33,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.25,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddSubtractToggleButton extends StatelessWidget {
  const _AddSubtractToggleButton({
    required this.isAddMode,
    required this.onTap,
  });

  final bool isAddMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = isAddMode
        ? _MacroHomePageState.controlButtonColor
        : const Color(0xFF8A2E2E);

    return SizedBox(
      width: 50,
      height: 50,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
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
              colors: [
                Color.alphaBlend(const Color(0x26000000), backgroundColor),
                backgroundColor,
              ],
            ),
            shape: BoxShape.circle,
            border: const Border.fromBorderSide(
              BorderSide(
                color: _MacroHomePageState.controlButtonBorder,
                width: 2,
              ),
            ),
          ),
          child: Center(
            child: Text(
              isAddMode ? '+' : '-',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                height: 1,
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
