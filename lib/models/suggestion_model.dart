import 'place_model.dart';

class Suggestion {
  final String message;
  final String reasoning;
  final List<Place> places;
  final String mood;
  final String timeAvailable;

  Suggestion({
    required this.message,
    required this.reasoning,
    required this.places,
    required this.mood,
    required this.timeAvailable,
  });
}
