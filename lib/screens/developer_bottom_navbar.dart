import 'package:flutter/material.dart';

import '../constants/colors.dart';

class DeveloperBottomNavBar extends StatelessWidget {
  const DeveloperBottomNavBar({
    super.key,
    this.onResetApp,
    this.onGenerateRandomData,
  });

  final VoidCallback? onResetApp;
  final VoidCallback? onGenerateRandomData;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: onResetApp,
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Reset App'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.text,
              ),
            ),
            TextButton.icon(
              onPressed: onGenerateRandomData,
              icon: const Icon(Icons.science_outlined),
              label: const Text('Generate Test Data'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
