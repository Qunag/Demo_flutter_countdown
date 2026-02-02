import 'package:flutter/material.dart';

/// Widget hiển thị kết quả tính toán
class ComputationResultCard extends StatelessWidget {
  final String result;
  final bool isLoading;

  const ComputationResultCard({
    super.key,
    required this.result,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200, width: 2),
      ),
      child: Center(
        child: isLoading ? _buildLoadingView() : _buildResultView(),
      ),
    );
  }

  Widget _buildLoadingView() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: CircularProgressIndicator(strokeWidth: 6),
        ),
        SizedBox(height: 20),
        Text(
          'Đang tính toán...\n\n'
          ' Xem Animation & Timer!',
          textAlign: TextAlign.center,
          style: TextStyle(fontStyle: FontStyle.italic, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildResultView() {
    return Text(
      result,
      style: const TextStyle(fontSize: 15, height: 1.6),
      textAlign: TextAlign.center,
    );
  }
}
