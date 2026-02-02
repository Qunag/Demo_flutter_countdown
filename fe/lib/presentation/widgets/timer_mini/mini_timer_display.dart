import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/time_formatter.dart';
import '../../../core/utils/color_helper.dart';
import '../../providers/countdown_provider.dart';

/// Widget hiển thị ô đếm giờ mini (200x200)
class MiniTimerDisplay extends StatelessWidget {
  const MiniTimerDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CountdownProvider>(
      builder: (context, provider, _) {
        return StreamBuilder<int>(
          stream: provider.countdownStream,
          initialData: provider.seconds,
          builder: (context, snapshot) {
            final seconds = snapshot.data ?? 0;
            final timeString = TimeFormatter.formatTime(seconds);
            final timeColor = ColorHelper.getColorForSeconds(seconds);

            return Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: timeColor.withOpacity(0.1),
                border: Border.all(color: timeColor, width: 4),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: timeColor.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Hiển thị thời gian
                  Text(
                    timeString,
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: timeColor,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Hiển thị trạng thái
                  Text(
                    provider.isRunning ? 'Đang chạy' : 'Đã dừng',
                    style: TextStyle(
                      fontSize: 14,
                      color: timeColor,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
