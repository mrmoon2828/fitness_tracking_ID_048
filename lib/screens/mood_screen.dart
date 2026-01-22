import 'package:flutter/material.dart';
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
  bool _isLoading = false;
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
    _storageService = StorageService();
    await _loadMood();
  }

  Future<void> _loadMood() async {
    setState(() => _isLoading = true);
    try {
      final mood = await _storageService.getMood(widget.date);
      setState(() {
        _mood = mood;
      });
    } catch (e) {
      print('Error loading mood: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading mood: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectMood(String moodText) async {
    final mood = Mood(mood: moodText, date: widget.date);
    
    // Update UI immediately
    setState(() {
      _mood = mood;
    });

    // Save to Supabase
    try {
      await _storageService.saveMood(mood);
      // Reload to confirm save and ensure we have the latest data
      await _loadMood();
    } catch (e) {
      print('Error saving mood: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving mood: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mood Tracker')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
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
