import 'dart:isolate';
import 'package:flutter/foundation.dart';

/// Service xử lý tác vụ nặng với Isolates
class IsolateService {
  /// Tính số Fibonacci bằng đệ quy (cách chậm nhất - để demo)
  static int _calculateFibonacci(int n) {
    if (n <= 1) return n;
    return _calculateFibonacci(n - 1) + _calculateFibonacci(n - 2);
  }

  /// Entry point cho Isolate
  static void _isolateEntryPoint(SendPort sendPort) {
    final receivePort = ReceivePort();
    sendPort.send(receivePort.sendPort);

    receivePort.listen((message) {
      if (message is int) {
        final startTime = DateTime.now();
        final result = _calculateFibonacci(message);
        final duration = DateTime.now().difference(startTime).inMilliseconds;

        sendPort.send({'result': result, 'duration': duration});
      }
    });
  }

  ///CÁCH 1: Chạy trên Main Thread (UI bị đơ)
  Future<Map<String, dynamic>> computeOnMainThread(int number) async {
    final startTime = DateTime.now();
    final result = _calculateFibonacci(number);
    final duration = DateTime.now().difference(startTime).inMilliseconds;

    return {'result': result, 'duration': duration, 'method': 'Main Thread'};
  }

  ///CÁCH 2: Chạy trên Isolate (UI không bị đơ)
  /// Note: Không hoạt động trên Web platform
  Future<Map<String, dynamic>> computeOnIsolate(int number) async {
    // Kiểm tra platform
    if (kIsWeb) {
      // Trên Web, fallback về compute()
      return computeWithHelper(number);
    }

    final receivePort = ReceivePort();

    final isolate = await Isolate.spawn(
      _isolateEntryPoint,
      receivePort.sendPort,
    );

    final SendPort isolateSendPort = await receivePort.first;
    isolateSendPort.send(number);

    final response = await receivePort.take(2).last as Map<String, dynamic>;

    receivePort.close();
    isolate.kill(priority: Isolate.immediate);

    return {
      'result': response['result'],
      'duration': response['duration'],
      'method': 'Isolate',
    };
  }

  ///CÁCH 3: Dùng compute() (Đơn giản nhất)
  Future<Map<String, dynamic>> computeWithHelper(int number) async {
    final startTime = DateTime.now();
    final result = await compute(_calculateFibonacci, number);
    final duration = DateTime.now().difference(startTime).inMilliseconds;

    return {'result': result, 'duration': duration, 'method': 'compute()'};
  }
}
