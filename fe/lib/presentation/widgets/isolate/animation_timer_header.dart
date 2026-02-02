import 'dart:async';
import 'package:flutter/material.dart';

/// Widget header hiển thị Animation và Timer để test UI blocking
class AnimationTimerHeader extends StatefulWidget {
  const AnimationTimerHeader({super.key});

  @override
  State<AnimationTimerHeader> createState() => _AnimationTimerHeaderState();
}

class _AnimationTimerHeaderState extends State<AnimationTimerHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Timer? _timer;
  int _timerCount = 0;

  @override
  void initState() {
    super.initState();

    // Animation quay liên tục
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    // Timer đếm giây
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _timerCount++);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.purple.shade50,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Animation test
          _buildAnimationIndicator(),
          // Timer test
          _buildTimerIndicator(),
        ],
      ),
    );
  }

  Widget _buildAnimationIndicator() {
    return Column(
      children: [
        RotationTransition(
          turns: _animationController,
          child: const Icon(Icons.refresh, size: 50, color: Colors.purple),
        ),
        const SizedBox(height: 8),
        const Text(
          'Animation',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const Text(
          '(Dừng = UI đơ)',
          style: TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildTimerIndicator() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.purple.shade300, width: 2),
          ),
          child: Text(
            '$_timerCount s',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Timer',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const Text(
          '(Dừng = UI đơ)',
          style: TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }
}
