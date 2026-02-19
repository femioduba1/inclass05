import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
    debugShowCheckedModeBanner: false,
  ));
}

// STARTER CODE STRUCTURE (kept)
class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;

  // Part 2 (Advanced): Energy bar + energy logic (short + clean)
  int energyLevel = 80;

  // Part 1: Name customization
  final TextEditingController _nameController = TextEditingController();

  // Part 1: Auto hunger timer
  Timer? _hungerTimer;

  @override
  void initState() {
    super.initState();
    _startAutoHunger();
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _startAutoHunger() {
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      setState(() {
        hungerLevel = (hungerLevel + 5).clamp(0, 100);
        _updateHappiness();
        _checkLoss();
      });
    });
  }

  // STARTER CODE METHODS (kept + small additions)
  void _playWithPet() {
    setState(() {
      happinessLevel = (happinessLevel + 10).clamp(0, 100);
      energyLevel = (energyLevel - 10).clamp(0, 100); // energy logic
      _updateHunger();
      _checkWin();
      _checkLoss();
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel = (hungerLevel - 10).clamp(0, 100);
      energyLevel = (energyLevel + 5).clamp(0, 100); // energy logic
      _updateHappiness();
      _checkWin();
      _checkLoss();
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel = (happinessLevel - 20).clamp(0, 100);
    } else {
      happinessLevel = (happinessLevel + 10).clamp(0, 100);
    }
  }

  void _updateHunger() {
    hungerLevel = (hungerLevel + 5).clamp(0, 100);
    if (hungerLevel == 100) {
      happinessLevel = (happinessLevel - 20).clamp(0, 100);
    }
  }

  // Part 1: Dynamic color change using ColorFiltered
  Color _moodColor(int happiness) {
    if (happiness > 70) return Colors.green;
    if (happiness >= 30) return Colors.yellow;
    return Colors.red;
  }

  // Part 1: Mood indicator
  String _moodText() {
    if (happinessLevel > 70) return "Happy";
    if (happinessLevel >= 30) return "Neutral";
    return "Unhappy";
  }

  String _moodEmoji() {
    if (happinessLevel > 70) return "😄";
    if (happinessLevel >= 30) return "🙂";
    return "😢";
  }

  // Part 1: Win/Loss (simple, not 3-minute tracking)
  void _checkWin() {
    if (happinessLevel > 80 && hungerLevel < 80) {
      _showDialog("You Win 🎉", "$petName is thriving!");
    }
  }

  void _checkLoss() {
    // Loss: Hunger reaches 100 AND Happiness drops to 10
    if (hungerLevel == 100 && happinessLevel <= 10) {
      _showDialog("Game Over 💀", "$petName is too hungry and unhappy.");
    }
  }

  void _showDialog(String title, String message) {
    // prevent spam dialogs
    if (!mounted) return;

    // Only show one dialog at a time
    if (ModalRoute.of(context)?.isCurrent != true) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _setName() {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;

    setState(() {
      petName = newName;
      _nameController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final energyProgress = energyLevel / 100;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Pet'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Name customization (Part 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: "Enter pet name",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _setName,
                      child: const Text("Set"),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Text('Name: $petName', style: const TextStyle(fontSize: 20.0)),
              const SizedBox(height: 10),

              // Mood indicator (Part 1)
              Text(
                'Mood: ${_moodText()} ${_moodEmoji()}',
                style: const TextStyle(fontSize: 20.0),
              ),

              const SizedBox(height: 10),
              Text('Happiness Level: $happinessLevel',
                  style: const TextStyle(fontSize: 20.0)),
              const SizedBox(height: 10),
              Text('Hunger Level: $hungerLevel',
                  style: const TextStyle(fontSize: 20.0)),

              const SizedBox(height: 16),

              // Advanced: Energy bar widget
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Energy Level: $energyLevel',
                        style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: energyProgress),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Pet image with dynamic color (Part 1)
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(happinessLevel),
                  BlendMode.modulate,
                ),
                child: Image.asset(
                  'assets/pet_image.png',
                  height: 180,
                ),
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: _playWithPet,
                child: const Text('Play with Your Pet'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _feedPet,
                child: const Text('Feed Your Pet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
