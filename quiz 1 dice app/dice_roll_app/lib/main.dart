import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Simple Dice',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const DiceHomePage(),
    );
  }
}

/// DiceHomePage: A simple, beginner-friendly dice roller.
/// - Tap the image or press the button to roll the dice (1-6)
/// - Uses setState() to update the UI
class DiceHomePage extends StatefulWidget {
  const DiceHomePage({super.key});

  @override
  State<DiceHomePage> createState() => _DiceHomePageState();
}

class _DiceHomePageState extends State<DiceHomePage> {
  final Random _random = Random();
  int _diceValue = 1; // Current face shown (1..6)

  void _rollDice() {
    // Generate a random number from 1 to 6 and update the state
    setState(() {
      _diceValue = _random.nextInt(6) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primaryContainer,
        title: const Text('Simple Dice App'),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Responsive sizing for the dice image: use smaller screen dimension
          // Keep some headroom for text and button to avoid overflow
          final double shorterSide =
              constraints.biggest.shortestSide; // min(width, height)
          final double diceSize =
              (shorterSide * 0.5).clamp(120.0, 360.0) as double; // keep within 120-360
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Tap the dice or press the button to roll',
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                // Tappable dice image
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _rollDice,
                  child: Semantics(
                    label: 'Dice showing $_diceValue',
                    button: true,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/image${_diceValue}.png',
                        width: diceSize,
                        height: diceSize,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          // Helpful message if assets are missing
                          return Container(
                            width: diceSize,
                            height: diceSize,
                            color: theme.colorScheme.surfaceVariant,
                            alignment: Alignment.center,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'Missing image: assets/images/image${_diceValue}.png\nAdd image1.png ... image6.png',
                                style: theme.textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'You rolled: $_diceValue',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 200,
                  child: ElevatedButton.icon(
                    onPressed: _rollDice,
                    icon: const Icon(Icons.casino),
                    label: const Text('Roll Dice'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
