import 'package:flutter/material.dart';

class IntroductionPage extends StatelessWidget {
  const IntroductionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MacroTarget'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome to MacroTarget',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'More data = more accurate.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            SizedBox(height: 16),
            Text('Biometric Data (placeholder)'),
            SizedBox(height: 8),
            Text('- Age'),
            Text('- Gender'),
            Text('- Weight (+ lb/kg)'),
            Text('- Height (+ in/cm)'),
            Text('- Fat%'),
            Text('- Lean Muscle Mass'),
            SizedBox(height: 16),
            Text('Alternative Path (placeholder)'),
            SizedBox(height: 8),
            Text('- Waist Measurement (+ in/cm)'),
            Text('- Less accurate notice + confirmation toggle'),
          ],
        ),
      ),
    );
  }
}
