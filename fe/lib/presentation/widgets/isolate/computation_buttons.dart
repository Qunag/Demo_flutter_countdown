import 'package:flutter/material.dart';

/// Widget chứa 2 buttons để test Main Thread vs Isolate
class ComputationButtons extends StatelessWidget {
  final VoidCallback onMainThreadPressed;
  final VoidCallback onIsolatePressed;
  final bool isLoading;

  const ComputationButtons({
    super.key,
    required this.onMainThreadPressed,
    required this.onIsolatePressed,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Main Thread Button
        _buildButton(
          text: 'Main Thread (Animation DỪNG)',
          color: Colors.deepOrange,
          onPressed: onMainThreadPressed,
        ),
        const SizedBox(height: 12),
        // Isolate Button
        _buildButton(
          text: 'Isolate (Animation VẪN QUAY)',
          color: Colors.teal,
          onPressed: onIsolatePressed,
        ),
      ],
    );
  }

  Widget _buildButton({
    required String text,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 3,
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
