import 'dart:async';
import 'package:flutter/material.dart';

class CountdownTab extends StatefulWidget {
  const CountdownTab({super.key});

  @override
  State<CountdownTab> createState() => _CountdownTabState();
}

class _CountdownTabState extends State<CountdownTab> {
  int _initialSeconds = 60;
  int _remainingSeconds = 60;
  bool _isRunning = false;
  Timer? _timer;

  void _setDuration(int seconds) {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _initialSeconds = seconds;
      _remainingSeconds = seconds;
    });
  }

  void _adjustTime(int delta) {
    if (_isRunning) return;
    final updated = (_remainingSeconds + delta).clamp(10, 3600);
    setState(() {
      _initialSeconds = updated;
      _remainingSeconds = updated;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      if (_remainingSeconds == 0) _remainingSeconds = _initialSeconds;
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          _timer?.cancel();
          setState(() => _isRunning = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Время вышло!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _initialSeconds;
    });
  }

  String _formatSeconds(int total) {
    final m = (total ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _initialSeconds > 0 ? _remainingSeconds / _initialSeconds : 0.0;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Wrap(
            spacing: 8,
            children: [
              ActionChip(label: const Text('10 сек'), onPressed: () => _setDuration(10)),
              ActionChip(label: const Text('1 мин'), onPressed: () => _setDuration(60)),
              ActionChip(label: const Text('5 мин'), onPressed: () => _setDuration(300)),
              ActionChip(label: const Text('15 мин'), onPressed: () => _setDuration(900)),
            ],
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 220,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 12,
                  backgroundColor: Colors.grey.withOpacity(0.2),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatSeconds(_remainingSeconds),
                    style: const TextStyle(
                      fontSize: 50,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton.outlined(
                        onPressed: _isRunning ? null : () => _adjustTime(-10),
                        icon: const Icon(Icons.remove),
                      ),
                      const SizedBox(width: 12),
                      IconButton.outlined(
                        onPressed: _isRunning ? null : () => _adjustTime(10),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _toggleTimer,
                icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                label: Text(_isRunning ? 'Пауза' : 'Старт'),
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: _resetTimer,
                icon: const Icon(Icons.refresh),
                label: const Text('Сброс'),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
