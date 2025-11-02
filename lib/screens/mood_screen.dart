import 'package:flutter/material.dart';
import '../models/mood_model.dart';
import '../widgets/mood_card.dart';
import 'time_screen.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // ✨ حساب صحيح للـ Interval (القيمة النهائية لازم تكون <= 1.0)
    _animations = List.generate(
      5,
      (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(
            index * 0.1, // البداية
            (index * 0.1) + 0.6, // النهاية (أقصى قيمة: 0.4 + 0.6 = 1.0)
            curve: Curves.easeOutBack,
          ),
        ),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moods = [
      Mood(
        emoji: "😊",
        label: "Happy",
        color: const Color(0xFFFBBF24),
        lightColor: const Color(0xFFFEF3C7),
      ),
      Mood(
        emoji: "😔",
        label: "Sad",
        color: const Color(0xFF60A5FA),
        lightColor: const Color(0xFFDBEAFE),
      ),
      Mood(
        emoji: "😴",
        label: "Tired",
        color: const Color(0xFF8B5CF6),
        lightColor: const Color(0xFFEDE9FE),
      ),
      Mood(
        emoji: "😎",
        label: "Adventurous",
        color: const Color(0xFFEC4899),
        lightColor: const Color(0xFFFCE7F3),
      ),
      Mood(
        emoji: "🤯",
        label: "Stressed",
        color: const Color(0xFFEF4444),
        lightColor: const Color(0xFFFEE2E2),
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF3F4F6), Color(0xFFE5E7EB)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              FadeTransition(
                opacity: _controller,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -0.5),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: _controller,
                      curve: Curves.easeOut,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text(
                          "How are you feeling?",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Choose your current mood",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.95,
                    children: List.generate(moods.length, (index) {
                      return AnimatedBuilder(
                        animation: _animations[index],
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _animations[index].value,
                            child: Opacity(
                              opacity: _animations[index].value.clamp(0.0, 1.0),
                              child: child,
                            ),
                          );
                        },
                        child: Hero(
                          tag: 'mood_${moods[index].label}',
                          child: Material(
                            color: Colors.transparent,
                            child: MoodCard(
                              mood: moods[index],
                              onTap: () {
                                Navigator.push(
                                  context,
                                  _createRoute(moods[index]),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Route _createRoute(Mood mood) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) =>
          TimeScreen(selectedMood: mood),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }
}
