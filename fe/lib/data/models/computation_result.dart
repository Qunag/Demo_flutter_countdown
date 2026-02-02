/// Model chứa kết quả tính toán
class ComputationResult {
  final int result;
  final int durationMs;
  final String method;

  ComputationResult({
    required this.result,
    required this.durationMs,
    required this.method,
  });

  factory ComputationResult.fromMap(Map<String, dynamic> map) {
    return ComputationResult(
      result: map['result'] as int,
      durationMs: map['duration'] as int,
      method: map['method'] as String,
    );
  }

  String get formattedMessage {
    final emoji = method.contains('Main');
    final uiStatus = method.contains('Main')
        ? 'Animation & Timer đã DỪNG!'
        : 'Animation & Timer vẫn CHẠY!';

    return '$emoji $method\n\n'
        'Kết quả: $result\n'
        'Thời gian: $durationMs ms\n\n'
        '$uiStatus';
  }
}
