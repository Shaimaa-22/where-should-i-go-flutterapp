import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/place_model.dart';
import '../models/suggestion_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  static String get apiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';

  Future<Suggestion> getSuggestion({
    required String mood,
    required String timeAvailable,
    required List<Place> places,
  }) async {
    try {
      final prompt = _buildPrompt(mood, timeAvailable, places);

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: json.encode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are a friendly assistant suggesting places to visit in a warm and simple English style.',
            },
            {'role': 'user', 'content': prompt},
          ],
          'max_tokens': 200,
          'temperature': 0.8,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final message = data['choices'][0]['message']['content'];

        return Suggestion(
          message: message,
          reasoning: _getReasoningFromMood(mood),
          places: places,
          mood: mood,
          timeAvailable: timeAvailable,
        );
      }
    } catch (e) {
      print('Error getting AI suggestion: $e');
    }

    return _getMockSuggestion(mood, timeAvailable, places);
  }

  String _buildPrompt(String mood, String time, List<Place> places) {
    final placeNames = places.map((p) => p.name).join(', ');
    return '''
User feels: $mood
Available time: $time
Nearby places: $placeNames

Suggest one place from the list in a friendly and simple style (only two sentences). Use an appropriate emoji.
''';
  }

  String _getReasoningFromMood(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return 'Since you are happy, it’s a great time to try something new!';
      case 'sad':
        return 'Sometimes changing your environment can improve your mood.';
      case 'tired':
        return 'You need a quiet place to relax.';
      case 'adventurous':
        return 'It’s time to explore new places!';
      case 'stressed':
        return 'Take a break and relax a bit.';
      default:
        return 'Let me help you find the perfect spot.';
    }
  }

  Suggestion _getMockSuggestion(
    String mood,
    String time,
    List<Place> places,
  ) {
    String message;
    switch (mood.toLowerCase()) {
      case 'happy':
        message =
            'Since you’re feeling happy, how about visiting ${places.isNotEmpty ? places[0].name : "a nearby restaurant"} and enjoy your time? 🎉';
        break;
      case 'sad':
        message =
            'Sometimes a cup of coffee at ${places.isNotEmpty ? places[0].name : "a cozy café"} can change your mood ☕💙';
        break;
      case 'tired':
        message =
            'You seem tired, take it easy at ${places.isNotEmpty ? places[0].name : "a nearby park"} and relax 🌳';
        break;
      case 'adventurous':
        message =
            'Adventure time! Go explore ${places.isNotEmpty ? places[0].name : "a new place"} and have a unique experience 🚀';
        break;
      case 'stressed':
        message =
            'Take a deep breath and visit ${places.isNotEmpty ? places[0].name : "a quiet place"} to unwind 🧘‍♂️';
        break;
      default:
        message =
            'I have a nice suggestion for you! Try ${places.isNotEmpty ? places[0].name : "this place"} ✨';
    }

    return Suggestion(
      message: message,
      reasoning: _getReasoningFromMood(mood),
      places: places,
      mood: mood,
      timeAvailable: time,
    );
  }
}
