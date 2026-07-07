import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/card.dart';
import '../constants/colors.dart';
import '../constants/body_types.dart';

class IntroductionPage extends StatefulWidget {
  const IntroductionPage({super.key});

  @override
  State<IntroductionPage> createState() => _IntroductionPageState();
}

class _IntroductionPageState extends State<IntroductionPage> {
  final _formKey = GlobalKey<FormState>();

  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _bodyFatController = TextEditingController();
  final _leanMuscleController = TextEditingController();
  final _waistController = TextEditingController();

  String? _gender;
  String _weightUnit = 'kg';
  String _heightUnit = 'cm';
  String _waistUnit = 'cm';

  bool _useWaistPath = false;
  bool _waistLessAccurateConfirmed = false;
  TimeOfDay _dayBoundary = const TimeOfDay(hour: 3, minute: 0);

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _bodyFatController.dispose();
    _leanMuscleController.dispose();
    _waistController.dispose();
    super.dispose();
  }

  double? _toDouble(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed);
  }

  int? _toInt(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed);
  }

  String _formatTime(BuildContext context, TimeOfDay t) {
    return MaterialLocalizations.of(context).formatTimeOfDay(
      t,
      alwaysUse24HourFormat: false,
    );
  }

  Future<void> _pickDayBoundary() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dayBoundary,
    );
    if (picked != null) {
      setState(() => _dayBoundary = picked);
    }
  }

  BiologicalSex _sexFromSelection(String? value) {
    switch (value) {
      case 'male':
        return BiologicalSex.male;
      case 'female':
        return BiologicalSex.female;
      default:
        return BiologicalSex.other;
    }
  }

  WeightUnit _weightUnitFromSelection(String value) {
    return value == 'lb' ? WeightUnit.lb : WeightUnit.kg;
  }

  LengthUnit _lengthUnitFromSelection(String value) {
    return value == 'in' ? LengthUnit.inch : LengthUnit.cm;
  }

  bool _hasValue(TextEditingController controller) {
    return controller.text.trim().isNotEmpty;
  }

  bool get _canSave {
    final hasWeight = _hasValue(_weightController);
    final hasHeight = _hasValue(_heightController);
    final hasBodyFat = _hasValue(_bodyFatController);
    final hasWaist = _hasValue(_waistController);
    final hasBodyFatSource = hasBodyFat || hasWaist;
    final hasWaistConfirmation = !_useWaistPath || _waistLessAccurateConfirmed;

    return hasWeight && hasHeight && hasBodyFatSource && hasWaistConfirmation;
  }

  bool get _hasBodyCompData {
    return _hasValue(_bodyFatController) || _hasValue(_leanMuscleController);
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (_useWaistPath && !_waistLessAccurateConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Confirm waist is less accurate.')),
      );
      return;
    }

    final weightValue = _toDouble(_weightController.text);
    final leanMuscleMass = _toDouble(_leanMuscleController.text);
    final enteredBodyFat = _toDouble(_bodyFatController.text);
    final heightValue = _toDouble(_heightController.text);
    final waistValue = _toDouble(_waistController.text);

    final sex = _sexFromSelection(_gender);
    final weightUnit = _weightUnitFromSelection(_weightUnit);
    final heightUnit = _lengthUnitFromSelection(_heightUnit);
    final waistUnit = _lengthUnitFromSelection(_waistUnit);

    final leanMusclePercent = BodyTypeCalculator.calculateLeanMusclePercent(
      leanMuscleMass: leanMuscleMass,
      bodyWeight: weightValue,
      weightUnit: weightUnit,
    );

    final resolvedBodyFatPercent = BodyTypeCalculator.resolveBodyFatPercent(
      sex: sex,
      enteredBodyFatPercent: enteredBodyFat,
      height: heightValue,
      heightUnit: heightUnit,
      waist: waistValue,
      waistUnit: waistUnit,
    );

    if (leanMusclePercent == null || resolvedBodyFatPercent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter enough data to calculate body type: '
            'Weight + Lean Muscle Mass, and Body Fat % or Height + Waist.',
          ),
        ),
      );
      return;
    }

    final bodyType = BodyTypeCalculator.classify(
      sex: sex,
      bodyFatPercent: resolvedBodyFatPercent,
      leanMusclePercent: leanMusclePercent,
    );

    final dayBoundaryTime = _formatTime(context, _dayBoundary);
    final box = await Hive.openBox('app');

    final payload = <String, dynamic>{
      'age': _toInt(_ageController.text),
      'gender': _gender,
      'weightValue': weightValue,
      'weightUnit': _weightUnit,
      'heightValue': heightValue,
      'heightUnit': _heightUnit,
      'bodyFatPercent': enteredBodyFat,
      'leanMuscleMass': leanMuscleMass,
      'waistValue': waistValue,
      'waistUnit': _waistUnit,
      'useWaistPath': _useWaistPath,
      'waistLessAccurateConfirmed': _waistLessAccurateConfirmed,
      'dayBoundaryTime': dayBoundaryTime,
      'onboardingCompleted': true,
      'updatedAt': DateTime.now().toIso8601String(),
      'resolvedBodyFatPercent': resolvedBodyFatPercent,
      'leanMusclePercent': leanMusclePercent,
      'bodyType9': bodyType.name,
    };

    await box.put('user_profile', payload);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved locally.')),
    );
  }

  OutlineInputBorder _fieldBorder() {
    return const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
      borderSide: BorderSide(color: AppColors.foregroundLowLight),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    final border = _fieldBorder();

    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      floatingLabelAlignment: FloatingLabelAlignment.center,
      labelStyle: const TextStyle(fontSize: 12),
      floatingLabelStyle: const TextStyle(fontSize: 12),
      border: border,
      enabledBorder: border,
      focusedBorder: border,
      errorBorder: border,
      focusedErrorBorder: border,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MacroTarget'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome to MacroTarget',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text('More Data = Better Estimates'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ageController,
                          onChanged: (_) => setState(() {}),
                          keyboardType: TextInputType.number,
                          decoration: _fieldDecoration('Age'),
                          validator: (v) {
                            final text = (v ?? '').trim();
                            if (text.isEmpty) return null;
                            final value = _toInt(text);
                            if (value == null || value < 1 || value > 120) {
                              return 'Invalid age';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _gender,
                          decoration: _fieldDecoration('Gender'),
                          items: const [
                            DropdownMenuItem(
                                value: 'male', child: Text('Male')),
                            DropdownMenuItem(
                                value: 'female', child: Text('Female')),
                            DropdownMenuItem(
                                value: 'other', child: Text('Other')),
                          ],
                          onChanged: (v) => setState(() => _gender = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _weightController,
                                onChanged: (_) => setState(() {}),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                decoration: _fieldDecoration('Weight*'),
                                validator: (v) {
                                  final text = (v ?? '').trim();
                                  if (text.isEmpty) return null;
                                  final value = _toDouble(text);
                                  if (value == null || value <= 0) {
                                    return 'Invalid';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _weightUnit,
                                items: const [
                                  DropdownMenuItem(
                                      value: 'lb', child: Text('lb')),
                                  DropdownMenuItem(
                                      value: 'kg', child: Text('kg')),
                                ],
                                onChanged: (v) =>
                                    setState(() => _weightUnit = v ?? 'lb'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _heightController,
                                onChanged: (_) => setState(() {}),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                decoration: _fieldDecoration('Height*'),
                                validator: (v) {
                                  final text = (v ?? '').trim();
                                  if (text.isEmpty) return null;
                                  final value = _toDouble(text);
                                  if (value == null || value <= 0) {
                                    return 'Invalid';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _heightUnit,
                                items: const [
                                  DropdownMenuItem(
                                      value: 'in', child: Text('in')),
                                  DropdownMenuItem(
                                      value: 'cm', child: Text('cm')),
                                ],
                                onChanged: (v) =>
                                    setState(() => _heightUnit = v ?? 'in'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _bodyFatController,
                          onChanged: (_) => setState(() {}),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: _fieldDecoration('Body Fat %'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _leanMuscleController,
                          onChanged: (_) => setState(() {}),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: _fieldDecoration('Lean Muscle Mass'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'No Body Comp Data',
                      style: TextStyle(
                        color: _hasBodyCompData
                            ? AppColors.foregroundLowLight
                            : null,
                      ),
                    ),
                    value: _useWaistPath && !_hasBodyCompData,
                    onChanged: _hasBodyCompData
                        ? null
                        : (v) => setState(() => _useWaistPath = v),
                  ),
                  if (_useWaistPath) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _waistController,
                            onChanged: (_) => setState(() {}),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: _fieldDecoration('Waist'),
                            validator: (v) {
                              final text = (v ?? '').trim();
                              if (text.isEmpty) return null;
                              final value = _toDouble(text);
                              if (value == null || value <= 0) {
                                return 'Invalid waist';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _waistUnit,
                            items: const [
                              DropdownMenuItem(value: 'in', child: Text('in')),
                              DropdownMenuItem(value: 'cm', child: Text('cm')),
                            ],
                            onChanged: (v) =>
                                setState(() => _waistUnit = v ?? 'in'),
                          ),
                        ),
                      ],
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Waist is less accurate.'),
                      value: _waistLessAccurateConfirmed,
                      onChanged: (v) => setState(
                        () => _waistLessAccurateConfirmed = v ?? false,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('Day Reset:'),
                      const Spacer(),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _pickDayBoundary,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: ShapeDecoration(
                            shape: _fieldBorder(),
                          ),
                          child: Text(_formatTime(context, _dayBoundary)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton(
                      onPressed: _canSave ? _saveProfile : null,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.text,
                        foregroundColor: AppColors.background,
                        disabledBackgroundColor: AppColors.foregroundLowLight,
                        disabledForegroundColor: AppColors.text,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: BorderSide.none,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
