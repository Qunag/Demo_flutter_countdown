import 'package:flutter/material.dart';
import '../../data/models/computation_result.dart';
import '../../data/services/isolate_service.dart';

/// Provider quản lý state cho Isolate Demo
class IsolateDemoProvider extends ChangeNotifier {
  final IsolateService _isolateService;

  IsolateDemoProvider({IsolateService? isolateService})
    : _isolateService = isolateService ?? IsolateService();

  // State
  String _result = 'Nhập số và nhấn nút để bắt đầu tính toán';
  bool _isLoading = false;
  int _currentNumber = 42;

  // Getters
  String get result => _result;
  bool get isLoading => _isLoading;
  int get currentNumber => _currentNumber;

  /// Tính toán trên Main Thread
  Future<void> computeOnMainThread(int number) async {
    _currentNumber = number;
    _result = 'Đang tính toán trên Main Thread...\n(UI sẽ bị đơ)';
    _isLoading = true;
    notifyListeners();

    // Delay để UI update
    await Future.delayed(const Duration(milliseconds: 100));

    try {
      final response = await _isolateService.computeOnMainThread(number);
      final computationResult = ComputationResult.fromMap(response);

      _result = computationResult.formattedMessage;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _result = 'Lỗi: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tính toán với Isolate
  Future<void> computeWithIsolate(int number) async {
    _currentNumber = number;
    _result = 'Đang tính toán với Isolate...\n(UI vẫn mượt)';
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _isolateService.computeWithHelper(number);
      final computationResult = ComputationResult.fromMap(response);

      _result = computationResult.formattedMessage;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _result = 'Lỗi: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset về trạng thái ban đầu
  void reset() {
    _result = 'Nhập số và nhấn nút để bắt đầu tính toán';
    _isLoading = false;
    _currentNumber = 42;
    notifyListeners();
  }
}
