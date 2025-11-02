import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/mood_model.dart';
import '../models/suggestion_model.dart';
import '../services/location_service.dart';
import '../services/place_service.dart';
import '../services/ai_service.dart';
import '../widgets/suggestion_tile.dart';

class ResultsScreen extends StatefulWidget {
  final Mood mood;
  final String timeAvailable;

  const ResultsScreen({
    super.key,
    required this.mood,
    required this.timeAvailable,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with SingleTickerProviderStateMixin {
  final LocationService _locationService = LocationService();
  final PlacesService _placesService = PlacesService();
  final AIService _aiService = AIService();

  late AnimationController _animationController;
  bool _isLoading = true;
  Suggestion? _suggestion;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _loadSuggestions();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // ✨ Load suggestions
  Future<void> _loadSuggestions() async {
    try {
      // 1. Get current location
      Position? position = await _locationService.getCurrentLocation();

      if (position == null) {
        setState(() {
          _errorMessage = 'Unable to get your location. Please enable GPS.';
          _isLoading = false;
        });
        return;
      }

      // 2. Search nearby places
      final places = await _placesService.searchNearbyPlaces(
        latitude: position.latitude,
        longitude: position.longitude,
        mood: widget.mood.label,
        timeAvailable: widget.timeAvailable,
      );

      if (places.isEmpty) {
        setState(() {
          _errorMessage = 'No nearby places found right now.';
          _isLoading = false;
        });
        return;
      }

      // 3. Get AI-generated suggestion
      final suggestion = await _aiService.getSuggestion(
        mood: widget.mood.label,
        timeAvailable: widget.timeAvailable,
        places: places,
      );

      setState(() {
        _suggestion = suggestion;
        _isLoading = false;
      });

      _animationController.forward();
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              widget.mood.lightColor,
              widget.mood.lightColor.withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ✨ Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        'Your Suggestions',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: widget.mood.color,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // ✨ Content
              Expanded(
                child: _isLoading
                    ? _buildLoadingState()
                    : _errorMessage != null
                        ? _buildErrorState()
                        : _buildSuccessState(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✨ Loading state
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            widget.mood.emoji,
            style: const TextStyle(fontSize: 80),
          ),
          const SizedBox(height: 24),
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          const Text(
            'Searching for the best places for you...',
            style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  // ✨ Error state
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                });
                _loadSuggestions();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.mood.color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✨ Success state
  Widget _buildSuccessState() {
    if (_suggestion == null) return const SizedBox();

    return FadeTransition(
      opacity: _animationController,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✨ AI suggestion message
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: widget.mood.color.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.mood.emoji,
                        style: const TextStyle(fontSize: 32),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _suggestion!.reasoning,
                          style: TextStyle(
                            fontSize: 14,
                            color: widget.mood.color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _suggestion!.message,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.5,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Nearby Places:',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),

            const SizedBox(height: 16),

            // ✨ Places list
            ...List.generate(
              _suggestion!.places.length,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1.0, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: _animationController,
                      curve: Interval(
                        index * 0.1,
                        0.5 + (index * 0.1),
                        curve: Curves.easeOut,
                      ),
                    ),
                  ),
                  child: PlaceCard(
                    place: _suggestion!.places[index],
                    color: widget.mood.color,
                    isRecommended: index == 0,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
