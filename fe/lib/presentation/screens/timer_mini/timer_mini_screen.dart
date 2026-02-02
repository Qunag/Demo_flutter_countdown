import 'package:flutter/material.dart';
import '../../widgets/timer_mini/mini_appbar_timer.dart';
import '../../widgets/timer_mini/mini_timer_display.dart';
import '../../widgets/timer_mini/mini_timer_info_card.dart';

/// Màn hình mini chỉ hiển thị đồng hồ đếm ngược như một ô nhỏ
///
/// Nghiệp vụ:
/// - Hiển thị timer dưới dạng compact view (200x200)
/// - Đồng bộ real-time với màn hình chính
/// - Read-only view (không có controls)
/// - Hỗ trợ multiple listeners với Broadcast Stream
class TimerMiniScreen extends StatelessWidget {
  const TimerMiniScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(context), body: _buildBody());
  }

  /// Build AppBar với timer mini
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      title: const Text('Timer Mini View'),
      actions: const [
        MiniAppBarTimer(), // Widget tách riêng
      ],
    );
  }

  /// Build nội dung chính
  Widget _buildBody() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Title
            _buildTitle(),
            const SizedBox(height: 40),

            // Ô đếm giờ mini
            const MiniTimerDisplay(), // Widget tách riêng

            const SizedBox(height: 40),

            // Card thông tin
            const MiniTimerInfoCard(), // Widget tách riêng

            const SizedBox(height: 20),

            // Hint text
            _buildHintText(),
          ],
        ),
      ),
    );
  }

  /// Build title
  Widget _buildTitle() {
    return const Text(
      'ĐỒ ĐẾM GIỜ MINI',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.5,
      ),
    );
  }

  /// Build hint text
  Widget _buildHintText() {
    return const Text(
      'Timer này đồng bộ với màn hình chính!',
      style: TextStyle(
        fontSize: 12,
        fontStyle: FontStyle.italic,
        color: Colors.grey,
      ),
      textAlign: TextAlign.center,
    );
  }
}
