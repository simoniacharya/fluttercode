import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const DiceApp());
}

class DiceApp extends StatelessWidget {
  const DiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DiceScreen(),
    );
  }
}

class DiceScreen extends StatefulWidget {
  const DiceScreen({super.key});

  @override
  State<DiceScreen> createState() => _DiceScreenState();
}

class _DiceScreenState extends State<DiceScreen> {
  int diceNumber = 1;
  String message = "Oh you can do better";

  void rollDice() {
    setState(() {
      diceNumber = Random().nextInt(6) + 1; // 1–6
      switch (diceNumber) {
        case 1:
          message = "Oh you can do better!";
          break;
        case 2:
          message = "Doing progress!";
          break;
        case 3:
          message = "It is better!";
          break;
        case 4:
          message = "Great!";
          break;
        case 5:
          message = "Amazing!";
          break;
        case 6:
          message = "Excellent!";
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dice Roller"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/dice$diceNumber.png',
              width: 150,
              height: 150,
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: rollDice,
              child: const Text(
                "Roll Dice",
                style: TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
