import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/job.dart';
import 'job_card_visual.dart';

/// The interactive top card of the Job Stack.
///
/// TRICKY PART 1 — GESTURE VS TAP CONFLICT:
/// We deliberately register only pan callbacks (`onPanStart` /
/// `onPanUpdate` / `onPanEnd`) on the `GestureDetector` — never `onTap`.
/// Registering both a tap recognizer and a drag recognizer on the same
/// widget is what causes Flutter's gesture arena to arbitrarily award the
/// gesture to one recognizer, producing accidental swipes-on-tap or
/// taps-that-eat-drags. Instead, every gesture starts as a pan. We track
/// total displacement from the pan's start position; on `onPanEnd`, if that
/// displacement is below `_tapSlop` (8 logical pixels) we treat it as a tap
/// and invoke `widget.onTap` ourselves — otherwise we run the swipe logic.
/// This gives us a single, deterministic recognizer with no arena race.
///
/// TRICKY PART 4 — ANIMATION SEQUENCING:
/// The fly-off-screen animation runs on an `AnimationController`. We add a
/// status listener once in `initState` and only invoke `onSwipedRight` /
/// `onSwipedLeft` when `status == AnimationStatus.completed` AND a swipe
/// was actually in-flight (`_pendingDirection != null`, so snap-back
/// animations — which reuse the same controller — never fire the
/// callback). This guarantees the card has fully left the screen before
/// the parent screen decides whether to push the Match screen, instead of
/// racing a `Future.delayed` against the animation duration.
class SwipeableCard extends StatefulWidget {
  final Job job;
  final VoidCallback onTap;
  final ValueChanged<String> onSwipedRight;
  final ValueChanged<String> onSwipedLeft;

  const SwipeableCard({
    super.key,
    required this.job,
    required this.onTap,
    required this.onSwipedRight,
    required this.onSwipedLeft,
  });

  @override
  State<SwipeableCard> createState() => SwipeableCardState();
}

class SwipeableCardState extends State<SwipeableCard>
    with SingleTickerProviderStateMixin {
  static const double _tapSlop = 8.0;
  static const double _swipeThresholdFraction = 0.4;
  static const double _maxRotationRadians = 15 * math.pi / 180;

  late final AnimationController _controller;
  Animation<Offset>? _positionAnimation;

  Offset _dragOffset = Offset.zero;
  bool _dragging = false;
  SwipeDirectionPending? _pendingDirection;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _controller.addListener(() {
      final anim = _positionAnimation;
      if (anim == null) return;
      setState(() {
        _dragOffset = anim.value;
      });
    });
    _controller.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      final pending = _pendingDirection;
      _pendingDirection = null;
      if (pending == SwipeDirectionPending.right) {
        widget.onSwipedRight(widget.job.id);
      } else if (pending == SwipeDirectionPending.left) {
        widget.onSwipedLeft(widget.job.id);
      }
      // If pending is null, this was a snap-back — no callback needed.
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    if (_controller.isAnimating) return;
    _dragging = true;
    _dragOffset = Offset.zero;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_dragging) return;
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_dragging) return;
    _dragging = false;

    if (_dragOffset.distance < _tapSlop) {
      setState(() => _dragOffset = Offset.zero);
      widget.onTap();
      return;
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final threshold = screenWidth * _swipeThresholdFraction;

    if (_dragOffset.dx.abs() > threshold) {
      _flyOffScreen(_dragOffset.dx > 0, screenWidth);
    } else {
      _snapBack();
    }
  }

  void _flyOffScreen(bool right, double screenWidth) {
    _pendingDirection =
        right ? SwipeDirectionPending.right : SwipeDirectionPending.left;
    final endX = right ? screenWidth * 1.6 : -screenWidth * 1.6;
    _positionAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(endX, _dragOffset.dy + 40),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward(from: 0);
  }

  void _snapBack() {
    _pendingDirection = null;
    _positionAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward(from: 0);
  }

  /// Lets the bottom action bar (✕ / ✓ buttons) trigger the exact same
  /// fly-off animation and callback path as a real drag, so button taps and
  /// swipes are indistinguishable to the rest of the app.
  void triggerProgrammaticSwipe(bool right) {
    if (_controller.isAnimating) return;
    final screenWidth = MediaQuery.of(context).size.width;
    _flyOffScreen(right, screenWidth);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double rotation = ((_dragOffset.dx / screenWidth) * _maxRotationRadians * 4)
        .clamp(-_maxRotationRadians, _maxRotationRadians)
        .toDouble();
    final threshold = screenWidth * _swipeThresholdFraction;
    final double rightOpacity = (_dragOffset.dx / threshold).clamp(0.0, 1.0).toDouble();
    final double leftOpacity = (-_dragOffset.dx / threshold).clamp(0.0, 1.0).toDouble();

    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Transform.translate(
        offset: _dragOffset,
        child: Transform.rotate(
          angle: rotation,
          child: Stack(
            children: [
              JobCardVisual(job: widget.job),
              // Swipe direction indicators — fade in as the drag extends.
              Positioned(
                top: 24,
                left: 24,
                child: Opacity(
                  opacity: leftOpacity,
                  child: _DirectionBadge(
                    icon: Icons.close,
                    color: Colors.red,
                  ),
                ),
              ),
              Positioned(
                top: 24,
                right: 24,
                child: Opacity(
                  opacity: rightOpacity,
                  child: _DirectionBadge(
                    icon: Icons.check,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum SwipeDirectionPending { left, right }

class _DirectionBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _DirectionBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 3),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.4), blurRadius: 10),
        ],
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }
}
