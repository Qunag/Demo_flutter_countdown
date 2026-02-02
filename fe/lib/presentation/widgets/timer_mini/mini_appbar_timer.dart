import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/countdown_provider.dart';

/// Widget hiển thị timer mini ở AppBar
class MiniAppBarTimer extends StatelessWidget {
  const MiniAppBarTimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Consumer<CountdownProvider>(
        builder: (context, provider, _) {
          return StreamBuilder<int>(
            stream: provider.countdownStream,
            initialData: provider.seconds,
            builder: (context, snapshot) {
              final seconds = snapshot.data ?? 0;
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${seconds}s',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
