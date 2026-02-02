import 'package:flutter/material.dart';
import 'dart:async';

/// Demo logic xử lý lỗi trong Stream cho countdown
/// Chỉ tập trung vào error handling logic, không có UI hoàn thiện
class StreamErrorDemo extends StatefulWidget {
  const StreamErrorDemo({super.key});

  @override
  State<StreamErrorDemo> createState() => _StreamErrorDemoState();
}

class _StreamErrorDemoState extends State<StreamErrorDemo> {
  StreamController<int>? _controller;
  StreamSubscription<int>? _subscription;
  Timer? _timer;
  int _seconds = 10;

  @override
  void initState() {
    super.initState();
    _initStreamWithErrorHandling();
  }

  /// 1: Khởi tạo Stream với error handling
  void _initStreamWithErrorHandling() {
    _controller = StreamController<int>.broadcast(
      onListen: () => debugPrint('Stream: Listener added'),
      onCancel: () => debugPrint('Stream: Listener cancelled'),
    );
  }

  /// 2: Subscribe stream với đầy đủ error handlers
  void _subscribeWithErrorHandling() {
    _subscription = _controller?.stream.listen(
      // onData: Xử lý dữ liệu bình thường
      (data) {
        if (mounted) {
          setState(() => _seconds = data);
        }
      },
      // onError: Bắt lỗi từ stream
      onError: (error, stackTrace) {
        debugPrint('Stream Error: $error');
        debugPrint('StackTrace: $stackTrace');

        // Xử lý theo loại lỗi
        if (error is StateError) {
          debugPrint('StateError - Stream đã đóng hoặc invalid state');
        } else if (error is TimeoutException) {
          debugPrint('TimeoutException - Retry logic có thể áp dụng');
        }

        // Update UI nếu widget còn mounted
        if (mounted) {
          setState(() {
            // Handle error state
          });
        }
      },
      // onDone: Stream kết thúc bình thường
      onDone: () {
        debugPrint('Stream completed');
        if (mounted) {
          setState(() {
            // Handle completion
          });
        }
      },

      cancelOnError: false,
    );
  }

  /// 3: Transform stream với validation và error handling
  Stream<int> _transformStreamWithValidation(Stream<int> source) {
    return source
        // handleError: Xử lý lỗi trước khi đến listener
        .handleError((error) {
          debugPrint('Handled error in stream: $error');
        })
        // transform: Validate và transform dữ liệu
        .transform(
          StreamTransformer<int, int>.fromHandlers(
            handleData: (data, sink) {
              // Validate dữ liệu trước khi emit
              if (data < 0) {
                sink.addError('Invalid value: $data cannot be negative');
              } else if (data > 3600) {
                sink.addError('Invalid value: $data exceeds maximum');
              } else {
                sink.add(data);
              }
            },
            handleError: (error, stackTrace, sink) {
              // Transform error thành dạng user-friendly
              sink.addError('Processed error: $error');
            },
          ),
        )
        // where: Filter dữ liệu
        .where((data) => data >= 0);
  }

  /// 4: Start countdown với try-catch
  void _startWithBasicErrorHandling() {
    _timer?.cancel();
    int current = 10;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      try {
        current--;

        // Validate trước khi emit
        if (current < 0) {
          throw StateError('Countdown cannot be negative');
        }

        // Check stream state trước khi add
        if (_controller == null) {
          throw StateError('StreamController is null');
        }
        if (_controller!.isClosed) {
          throw StateError('StreamController is closed');
        }

        // Emit value
        _controller!.add(current);

        if (current == 0) {
          timer.cancel();
        }
      } catch (e, stackTrace) {
        debugPrint('Error in countdown: $e');
        debugPrint('StackTrace: $stackTrace');

        // Add error vào stream
        _controller?.addError(e, stackTrace);

        // Stop timer
        timer.cancel();
      }
    });
  }

  /// 5: Start countdown với error recovery
  void _startWithRecovery() {
    _timer?.cancel();
    int current = 10;
    int errorCount = 0;
    const maxErrors = 3;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      try {
        current--;

        // Simulate random errors
        if (current == 5 && errorCount < maxErrors) {
          throw Exception('Temporary error at 5 seconds');
        }

        // Reset error count on success
        errorCount = 0;
        _controller?.add(current);

        if (current <= 0) {
          timer.cancel();
        }
      } on Exception catch (e) {
        // Recovery: Log và tiếp tục
        errorCount++;
        debugPrint('Recoverable error ($errorCount/$maxErrors): $e');

        if (errorCount >= maxErrors) {
          // Quá nhiều lỗi - dừng hẳn
          _controller?.addError('Too many errors: $e');
          timer.cancel();
        } else {
          // Tiếp tục với giá trị hiện tại
          _controller?.add(current);
        }
      } catch (e) {
        // Lỗi nghiêm trọng - dừng ngay
        _controller?.addError(e);
        timer.cancel();
      }
    });
  }

  /// 6: Start với retry logic
  void _startWithRetry() {
    _timer?.cancel();
    int current = 10;
    int retryCount = 0;
    const maxRetries = 3;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      try {
        current--;

        // Simulate network-like errors
        if (current == 3) {
          throw TimeoutException('Network timeout');
        }

        retryCount = 0; // Reset on success
        _controller?.add(current);

        if (current <= 0) timer.cancel();
      } on TimeoutException catch (e) {
        if (retryCount < maxRetries) {
          retryCount++;
          debugPrint('Retry $retryCount/$maxRetries: $e');
          current++; // Rollback để retry
        } else {
          _controller?.addError('Max retries exceeded: $e');
          timer.cancel();
        }
      }
    });
  }

  /// 7: Start với fallback value
  void _startWithFallback() {
    _timer?.cancel();
    int current = 10;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      try {
        current--;

        // Business validation
        if (current == 2) {
          throw FormatException('Invalid format at 2');
        }

        _controller?.add(current);
        if (current <= 0) timer.cancel();
      } catch (e) {
        debugPrint('Using fallback: $e');
        // Sử dụng fallback value thay vì error
        final fallback = current.clamp(0, 999);
        _controller?.add(fallback);
      }
    });
  }

  /// 9: Xử lý lỗi khi emit value
  void emitValueSafely(int value) {
    try {
      // Pre-emission checks
      if (_controller == null) {
        throw StateError('Controller is null');
      }

      if (_controller!.isClosed) {
        throw StateError('Controller is closed');
      }

      if (!_controller!.hasListener) {
        debugPrint('Warning: No listeners attached');
      }

      // Emit
      _controller!.add(value);
    } catch (e, stackTrace) {
      debugPrint('Failed to emit value: $e');

      // Try to add error if possible
      try {
        _controller?.addError(e, stackTrace);
      } catch (_) {
        debugPrint('Cannot add error - stream may be closed');
      }
    }
  }

  /// 10: Xử lý cleanup an toàn
  void stopCountdownSafely() {
    try {
      _timer?.cancel();
      _timer = null;
    } catch (e) {
      debugPrint('Error cancelling timer: $e');
    }
  }

  /// 11: Close stream an toàn
  void closeStreamSafely() {
    try {
      _subscription?.cancel();
      _subscription = null;

      if (_controller != null && !_controller!.isClosed) {
        _controller!.close();
      }
      _controller = null;
    } catch (e) {
      debugPrint('Error closing stream: $e');
    }
  }

  /// 12: Dispose với error handling
  @override
  void dispose() {
    try {
      stopCountdownSafely();
      closeStreamSafely();
    } catch (e) {
      debugPrint('Error during dispose: $e');
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stream Error Logic Demo')),
      body: StreamBuilder<int>(
        stream: _controller?.stream,
        initialData: _seconds,
        builder: (context, snapshot) {
          // 13: Xử lý error trong StreamBuilder
          if (snapshot.hasError) {
            final error = snapshot.error;

            // Log error
            debugPrint('StreamBuilder error: $error');

            // Xử lý theo type
            String message;
            if (error is StateError) {
              message = 'State Error: ${error.message}';
            } else if (error is TimeoutException) {
              message = 'Timeout: ${error.message}';
            } else if (error is ArgumentError) {
              message = 'Invalid Argument: ${error.message}';
            } else {
              message = 'Error: $error';
            }

            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 48),
                  Text(message, style: const TextStyle(color: Colors.red)),
                  ElevatedButton(
                    onPressed: () {
                      // Reinitialize stream
                      setState(() {
                        closeStreamSafely();
                        _initStreamWithErrorHandling();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // 14: Handle connection states
          if (snapshot.connectionState == ConnectionState.none) {
            return const Center(child: Text('Stream not connected'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Normal display
          return Center(
            child: Text(
              '${snapshot.data}',
              style: const TextStyle(fontSize: 48),
            ),
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _startWithBasicErrorHandling,
            child: const Icon(Icons.play_arrow),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            onPressed: stopCountdownSafely,
            child: const Icon(Icons.stop),
          ),
        ],
      ),
    );
  }
}
