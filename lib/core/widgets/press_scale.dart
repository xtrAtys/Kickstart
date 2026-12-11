import 'package:flutter/material.dart';

class PressScale extends StatefulWidget {
  const PressScale({
    required this.child,
    required this.onTap,
    super.key,
    this.scale = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: widget.onTap == null
        ? null
        : (_) => setState(() => _pressed = true),
    onPointerUp: widget.onTap == null
        ? null
        : (_) => setState(() => _pressed = false),
    onPointerCancel: widget.onTap == null
        ? null
        : (_) => setState(() => _pressed = false),
    child: GestureDetector(
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    ),
  );
}
