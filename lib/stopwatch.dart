import 'dart:async';
import 'package:flutter/material.dart';

class StopwatchTab extends StatefulWidget {
  const StopwatchTab({super.key});

  @override
  State<StopwatchTab> createState() => _StopwatchTabState();
}

class _StopwatchTabState extends State<StopwatchTab> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _uiTimer;
  final List<String> _laps = [];

  void _startStop() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _uiTimer?.cancel();
    } else {
      _stopwatch.start();
      _uiTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
        setState(() {});
      });
    }
    setState(() {});
  }

  void _recordLap() {
    if (_stopwatch.isRunning) {
      setState(() {
        _laps.insert(0, _formatElapsed(_stopwatch.elapsedMilliseconds));
      });
    }
  }

  void _reset() {
    _stopwatch.stop();
    _stopwatch.reset();
    _uiTimer?.cancel();
    setState(() => _laps.clear());
  }

  String _formatElapsed(int ms) {
    final m = (ms ~/ 60000).toString().padLeft(2, '0');
    final s = ((ms % 60000) ~/ 1000).toString().padLeft(2, '0');
    final h = ((ms % 1000) ~/ 10).toString().padLeft(2, '0');
    return '$m:$s.$h';
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRunning = _stopwatch.isRunning;
    final hasStarted = _stopwatch.elapsedMilliseconds > 0;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: Text(
                _formatElapsed(_stopwatch.elapsedMilliseconds),
                style: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.bold,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _startStop,
                icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
                label: Text(isRunning ? 'Пауза' : 'Старт'),
              ),
              const SizedBox(width: 10),
              FilledButton.tonalIcon(
                onPressed: isRunning ? _recordLap : null,
                icon: const Icon(Icons.flag),
                label: const Text('Круг'),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: hasStarted ? _reset : null,
                icon: const Icon(Icons.refresh),
                label: const Text('Сброс'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _laps.isEmpty
                ? Center(
                    child: Text(
                      'Нажмите «Круг» для отсечки времени',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.separated(
                    itemCount: _laps.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final lapNumber = _laps.length - index;
                      return ListTile(
                        leading: CircleAvatar(
                          radius: 14,
                          child: Text('$lapNumber', style: const TextStyle(fontSize: 12)),
                        ),
                        title: Text('Круг $lapNumber'),
                        trailing: Text(
                          _laps[index],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}