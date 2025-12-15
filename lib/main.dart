// Name: Chitturi Nirupamarayudu
// Course: MAD – Introduction to State MGMT
// Assignment: In-Class Activity #5
// Title: Digital Pet App with State Management

import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = '';
  bool nameSet = false;

  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 50;

  String selectedActivity = 'Play';
  Timer? hungerTimer;
  Timer? winTimer;
  bool gameOver = false;
  bool winner = false;

  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    startHungerTimer();
  }

  void startHungerTimer() {
    hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (!gameOver && !winner) {
        setState(() {
          hungerLevel += 5;
          if (hungerLevel > 100) hungerLevel = 100;
          if (hungerLevel > 80) happinessLevel -= 5;
          checkGameStatus();
        });
      }
    });
  }

  void startWinTimer() {
    winTimer?.cancel();
    winTimer = Timer(Duration(minutes: 3), () {
      if (happinessLevel > 80) {
        setState(() {
          winner = true;
        });
      }
    });
  }

  void checkGameStatus() {
    if (hungerLevel == 100 && happinessLevel <= 10) {
      gameOver = true;
      hungerTimer?.cancel();
    }

    if (happinessLevel > 80) {
      startWinTimer();
    }
  }

  void feedPet() {
    setState(() {
      hungerLevel -= 15;
      if (hungerLevel < 0) hungerLevel = 0;
      happinessLevel += 10;
      energyLevel += 5;
      checkGameStatus();
    });
  }

  void performActivity() {
    setState(() {
      if (selectedActivity == 'Play') {
        happinessLevel += 15;
        energyLevel -= 10;
        hungerLevel += 5;
      } else if (selectedActivity == 'Sleep') {
        energyLevel += 20;
        happinessLevel += 5;
      } else if (selectedActivity == 'Train') {
        happinessLevel += 10;
        energyLevel -= 15;
        hungerLevel += 10;
      }

      happinessLevel = happinessLevel.clamp(0, 100);
      energyLevel = energyLevel.clamp(0, 100);
      hungerLevel = hungerLevel.clamp(0, 100);

      checkGameStatus();
    });
  }

  Color getPetColor() {
    if (happinessLevel > 70) return Colors.green;
    if (happinessLevel >= 30) return Colors.yellow;
    return Colors.red;
  }

  String getMoodText() {
    if (happinessLevel > 70) return 'Happy 😄';
    if (happinessLevel >= 30) return 'Neutral 😐';
    return 'Unhappy 😢';
  }

  @override
  Widget build(BuildContext context) {
    if (!nameSet) {
      return Scaffold(
        appBar: AppBar(title: Text('Set Pet Name')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Enter Pet Name'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    petName = nameController.text;
                    nameSet = true;
                  });
                },
                child: Text('Start'),
              )
            ],
          ),
        ),
      );
    }

    if (gameOver) {
      return Scaffold(
        body: Center(
          child: Text(
            'Game Over 😵',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    if (winner) {
      return Scaffold(
        body: Center(
          child: Text(
            'You Win! 🎉',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Digital Pet')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Name: $petName', style: TextStyle(fontSize: 22)),
            SizedBox(height: 10),

            // Pet Image
            Container(
              height: 150,
              width: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: getPetColor(),
              ),
              child: Icon(Icons.pets, size: 80),
            ),

            SizedBox(height: 10),
            Text(getMoodText(), style: TextStyle(fontSize: 20)),

            SizedBox(height: 20),
            Text('Happiness: $happinessLevel'),
            Text('Hunger: $hungerLevel'),
            Text('Energy: $energyLevel'),

            SizedBox(height: 10),

            // Energy Bar
            LinearProgressIndicator(
              value: energyLevel / 100,
            ),

            SizedBox(height: 20),

            // Activity Selection
            DropdownButton<String>(
              value: selectedActivity,
              items: ['Play', 'Sleep', 'Train']
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedActivity = value!;
                });
              },
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: performActivity,
              child: Text('Perform Activity'),
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: feedPet,
              child: Text('Feed Pet'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    hungerTimer?.cancel();
    winTimer?.cancel();
    super.dispose();
  }
}
