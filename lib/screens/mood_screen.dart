import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/storage_service.dart';
import '../models/mood.dart';

class MoodScreen extends StatefulWidget {
  final DateTime date;

  const MoodScreen({super.key, required this.date});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  late StorageService _storageService;
  Mood? _mood;
  final List<String> _moodOptions = [
    '😊 Happy',
    '😐 Neutral',
    '😢 Sad',
    '😡 Angry',
    '😴 Tired',
  ];

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    final prefs = await SharedPreferences.getInstance();
    _storageService = StorageService(prefs);
    await _loadMood();
  }

  Future<void> _loadMood() async {
    final mood = await _storageService.getMood(widget.date);
    setState(() {
      _mood = mood;
    });
  }

  Future<void> _selectMood(String moodText) async {
    final mood = Mood(mood: moodText, date: widget.date);
    await _storageService.saveMood(mood);
    setState(() {
      _mood = mood;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mood Tracker')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'How are you feeling today?',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (_mood != null)
              Text(
                'Today\'s mood: ${_mood!.mood}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _moodOptions
                  .map(
                    (mood) => ElevatedButton(
                      onPressed: () => _selectMood(mood),
                      child: Text(mood),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
