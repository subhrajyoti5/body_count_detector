import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:body_count_detector/widgets/radar_painter.dart';

class ScanButton extends StatefulWidget {
  final VoidCallback onScan;
  final bool isScanning;

  const ScanButton({
    super.key,
    required this.onScan,
    this.isScanning = false,
  });

  @override
  State<ScanButton> createState() => _ScanButtonState();
}

class _ScanButtonState extends State<ScanButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap() {
    // Haptic feedback
    HapticFeedback.mediumImpact();
    widget.onScan();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    HapticFeedback.lightImpact();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final diameter = (width * 0.6).clamp(120.0, 300.0);

    return GestureDetector(
      onTap: widget.isScanning ? null : _onTap,
      onTapDown: widget.isScanning ? null : _onTapDown,
      onTapUp: widget.isScanning ? null : _onTapUp,
      onTapCancel: widget.isScanning ? null : _onTapCancel,
      child: AnimatedScale(
        scale: _isPressed && !widget.isScanning ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Colors.purple, Colors.pink],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withValues(alpha: 0.3),
                blurRadius: 10,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.isScanning)
                CustomPaint(
                  size: Size(diameter, diameter),
                  painter: RadarPainter(
                    animation: _controller,
                    color: Colors.white,
                  ),
                ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.isScanning ? Icons.search : Icons.radar,
                    size: diameter * 0.2,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.isScanning ? 'Scanning...' : 'Scan Now',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      )
          .animate()
          .scale(
            duration: const Duration(milliseconds: 200),
            begin: const Offset(1, 1),
            end: const Offset(0.95, 0.95),
            curve: Curves.easeInOut,
          )
          .scale(
            duration: const Duration(milliseconds: 200),
            begin: const Offset(0.95, 0.95),
            end: const Offset(1, 1),
            curve: Curves.easeInOut,
          ),
    );
  }
}
