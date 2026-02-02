import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/countdown_provider.dart';

/// Widget hiển thị thông tin chi tiết timer
class MiniTimerInfoCard extends StatelessWidget {
  const MiniTimerInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CountdownProvider>(
      builder: (context, provider, _) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Trạng thái
                _buildInfoRow(
                  label: 'Trạng thái:',
                  value: provider.isRunning ? 'Đang chạy' : 'Tạm dừng',
                  valueColor: provider.isRunning ? Colors.green : Colors.grey,
                ),
                const SizedBox(height: 8),
                // Thời gian
                _buildInfoRow(
                  label: 'Thời gian:',
                  child: StreamBuilder<int>(
                    stream: provider.countdownStream,
                    initialData: provider.seconds,
                    builder: (context, snapshot) {
                      return Text('${snapshot.data} giây');
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Build một row thông tin
  Widget _buildInfoRow({
    required String label,
    String? value,
    Color? valueColor,
    Widget? child,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        if (child != null)
          child
        else
          Text(value ?? '', style: TextStyle(color: valueColor)),
      ],
    );
  }
}
