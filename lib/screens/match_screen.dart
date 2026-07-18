import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/job.dart';
import 'home_shell.dart';

/// Screen 5 — Match Screen.
///
/// Pushed by JobStackScreen / JobDetailScreen only from inside their swipe
/// animation's `AnimationStatus.completed` callback (see Tricky Part 4 in
/// `swipeable_card.dart`), so by construction this screen never appears
/// while a card is still visibly animating off-screen.
class MatchScreen extends StatefulWidget {
  final Job job;

  const MatchScreen({super.key, required this.job});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();
    final rnd = math.Random();
    _pieces = List.generate(28, (i) => _ConfettiPiece.random(rnd));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade600,
      body: Stack(
        children: [
          // Simple confetti effect: colored rectangles falling + rotating.
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final size = MediaQuery.of(context).size;
              return Stack(
                children: [
                  for (final p in _pieces) p.build(context, size, _controller.value),
                ],
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _facePlaceholder(Icons.business, Colors.white),
                      const SizedBox(width: 12),
                      const Icon(Icons.favorite, color: Colors.pinkAccent, size: 32),
                      const SizedBox(width: 12),
                      _facePlaceholder(Icons.person, Colors.white),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    "It's a Match!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${job.title} at ${job.company}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 17),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Interview details will be shared via InternLoom.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Messaging is coming soon on InternLoom.')),
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                    label: const Text('Message recruiter', style: TextStyle(color: Colors.white)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white70)),
                  ),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Keep Swiping'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        // Reset the whole navigator stack to a fresh
                        // HomeShell opened directly on the My Activity tab
                        // (Applied sub-tab) — simpler and more robust than
                        // reaching into a screen buried in the old stack.
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const HomeShell(initialIndex: 1),
                          ),
                          (route) => false,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('View in My Activity'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _facePlaceholder(IconData icon, Color color) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.18),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }
}

class _ConfettiPiece {
  final double startX; // 0..1 fraction of width
  final double delay; // 0..1 fraction of animation
  final double speed; // fall speed multiplier
  final Color color;
  final double size;

  _ConfettiPiece({
    required this.startX,
    required this.delay,
    required this.speed,
    required this.color,
    required this.size,
  });

  factory _ConfettiPiece.random(math.Random rnd) {
    const colors = [
      Colors.amber,
      Colors.pinkAccent,
      Colors.lightBlueAccent,
      Colors.greenAccent,
      Colors.orangeAccent,
      Colors.white,
    ];
    return _ConfettiPiece(
      startX: rnd.nextDouble(),
      delay: rnd.nextDouble() * 0.4,
      speed: 0.7 + rnd.nextDouble() * 0.6,
      color: colors[rnd.nextInt(colors.length)],
      size: 6 + rnd.nextDouble() * 6,
    );
  }

  Widget build(BuildContext context, Size screenSize, double t) {
    final double rawProgress = ((t - delay) / (1 - delay)).clamp(0.0, 1.0).toDouble();
    final double progress = rawProgress * speed;
    final double dy = progress.clamp(0.0, 1.0).toDouble() * (screenSize.height + 40) - 20;
    final double dx = startX * screenSize.width + 12 * math.sin(progress * 10);
    final double opacity = progress > 0.9 ? ((1 - progress) * 10).clamp(0.0, 1.0).toDouble() : 1.0;
    return Positioned(
      left: dx,
      top: dy,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: progress * 8,
          child: Container(
            width: size,
            height: size * 1.6,
            color: color,
          ),
        ),
      ),
    );
  }
}
