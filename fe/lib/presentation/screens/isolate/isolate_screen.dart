import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/isolate_provider.dart';
import '../../widgets/isolate/animation_timer_header.dart';
import '../../widgets/isolate/fibonacci_input.dart';
import '../../widgets/isolate/computation_buttons.dart';
import '../../widgets/isolate/computation_result_card.dart';

/// Screen demo Isolates để tránh UI blocking
class IsolateDemoScreen extends StatefulWidget {
  const IsolateDemoScreen({super.key});

  @override
  State<IsolateDemoScreen> createState() => _IsolateDemoScreenState();
}

class _IsolateDemoScreenState extends State<IsolateDemoScreen> {
  final TextEditingController _numberController = TextEditingController(
    text: '42',
  );

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => IsolateDemoProvider(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Isolate Demo'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: Column(
          children: [
            // Header với Animation & Timer
            const AnimationTimerHeader(),

            // Content
            Expanded(
              child: Consumer<IsolateDemoProvider>(
                builder: (context, provider, child) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Input
                        FibonacciInput(controller: _numberController),

                        const SizedBox(height: 24),

                        // Buttons
                        ComputationButtons(
                          isLoading: provider.isLoading,
                          onMainThreadPressed: () {
                            final number =
                                int.tryParse(_numberController.text) ?? 42;
                            provider.computeOnMainThread(number);
                          },
                          onIsolatePressed: () {
                            final number =
                                int.tryParse(_numberController.text) ?? 42;
                            provider.computeWithIsolate(number);
                          },
                        ),

                        const SizedBox(height: 24),

                        // Kết quả
                        ComputationResultCard(
                          result: provider.result,
                          isLoading: provider.isLoading,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
