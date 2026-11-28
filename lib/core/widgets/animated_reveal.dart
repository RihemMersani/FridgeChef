import 'dart:async';
import 'package:flutter/material.dart';

/// Animation légère et réutilisable pour les éléments des listes.
/// Respecte le réglage système « réduire les animations ».
class AnimatedReveal extends StatefulWidget {
  final Widget child;
  final int index;
  final int delayStepMs;
  final Duration duration;
  final double offset;

  const AnimatedReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.delayStepMs = 65,
    this.duration = const Duration(milliseconds: 380),
    this.offset = 0.07,
  });

  @override
  State<AnimatedReveal> createState() => _AnimatedRevealState();
}

class _AnimatedRevealState extends State<AnimatedReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _position;
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final eased = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _opacity = Tween<double>(begin: 0, end: 1).animate(eased);
    _position = Tween<Offset>(
      begin: Offset(0, widget.offset),
      end: Offset.zero,
    ).animate(eased);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _delay?.cancel();
      _controller.value = 1;
    } else if (!_controller.isCompleted && _delay == null) {
      final delayMs = widget.index.clamp(0, 7).toInt() * widget.delayStepMs;
      _delay = Timer(Duration(milliseconds: delayMs), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _opacity,
    child: SlideTransition(position: _position, child: widget.child),
  );
}
