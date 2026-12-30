import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const TimerUtilityApp());

class TimerUtilityApp extends StatefulWidget {
  const TimerUtilityApp({super.key});

  @override
  State<TimerUtilityApp> createState() => _TimerUtilityAppState();
}

class _TimerUtilityAppState extends State<TimerUtilityApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      final isDark = _themeMode == ThemeMode.dark ||
          (_themeMode == ThemeMode.system &&
              WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                  Brightness.dark);
      _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Таймер и Секундомер',
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blueAccent,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blueAccent,
        brightness: Brightness.dark,
      ),
      home: MainHomeScreen(onToggleTheme: _toggleTheme),
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const MainHomeScreen({super.key, required this.onToggleTheme});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Секундомер' : 'Таймер'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: const [StopwatchTab(), CountdownTab()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Секундомер',
          ),
          NavigationDestination(
            icon: Icon(Icons.hourglass_empty),
            selectedIcon: Icon(Icons.hourglass_bottom),
            label: 'Таймер',
          ),
        ],
      ),
    );
  }
}
class LapRecord {
  final int lapNumber;
  final int lapMs;
  final int totalMs;

  const LapRecord({
    required this.lapNumber,
    required this.lapMs,
    required this.totalMs,
  });
}

class StopwatchTab extends StatefulWidget {
  const StopwatchTab({super.key});

  @override
  State<StopwatchTab> createState() => _StopwatchTabState();
}

class _StopwatchTabState extends State<StopwatchTab> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _uiTimer;
  final List<LapRecord> _laps = [];
  int _lastLapTotalMs = 0;

  void _startStop() {
    HapticFeedback.selectionClick();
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
      HapticFeedback.lightImpact();
      final total = _stopwatch.elapsedMilliseconds;
      final split = total - _lastLapTotalMs;
      _lastLapTotalMs = total;
      setState(() {
        _laps.insert(
          0,
          LapRecord(lapNumber: _laps.length + 1, lapMs: split, totalMs: total),
        );
      });
    }
  }

  void _reset() {
    HapticFeedback.mediumImpact();
    _stopwatch.stop();
    _stopwatch.reset();
    _uiTimer?.cancel();
    _lastLapTotalMs = 0;
    setState(() => _laps.clear());
  }

  String _format(int ms) {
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
    final currentLapMs = _stopwatch.elapsedMilliseconds - _lastLapTotalMs;

    int? fastestMs;
    int? slowestMs;
    if (_laps.length >= 2) {
      fastestMs = _laps.map((e) => e.lapMs).reduce((a, b) => a < b ? a : b);
      slowestMs = _laps.map((e) => e.lapMs).reduce((a, b) => a > b ? a : b);
      if (fastestMs == slowestMs) fastestMs = slowestMs = null;
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Text(
                  _format(_stopwatch.elapsedMilliseconds),
                  style: const TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                if (hasStarted)
                  Text(
                    'Круг: ${_format(currentLapMs)}',
                    style: TextStyle(
                      fontSize: 15,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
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
          const SizedBox(height: 16),
          Expanded(
            child: _laps.isEmpty
                ? Center(
                    child: Text(
                      'Нажмите «Круг» для отсечки',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.separated(
                    itemCount: _laps.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final lap = _laps[index];
                      final isFast = fastestMs != null && lap.lapMs == fastestMs;
                      final isSlow = slowestMs != null && lap.lapMs == slowestMs;
                      final color = isFast ? Colors.green : (isSlow ? Colors.redAccent : null);
                      final badge = isFast ? 'Лучший' : (isSlow ? 'Худший' : null);

                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: CircleAvatar(
                          radius: 14,
                          backgroundColor: color?.withValues(alpha: 0.2),
                          child: Text(
                            '${lap.lapNumber}',
                            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          'Круг ${lap.lapNumber}',
                          style: TextStyle(color: color, fontWeight: color != null ? FontWeight.w600 : null),
                        ),
                        subtitle: badge != null
                            ? Text(
                                badge,
                                style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold),
                              )
                            : null,
                        trailing: Text(
                          '+${_format(lap.lapMs)} | ${_format(lap.totalMs)}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: color,
                            fontFeatures: const [FontFeature.tabularFigures()],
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
  final List<int> _presets = List.of({10, 60, 300, 900});


  void _setDuration(int seconds) {
    HapticFeedback.selectionClick();
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _initialSeconds = seconds;
      _remainingSeconds = seconds;
    });
  }

    Future<void> _editPreset(int index) async {
    if (_isRunning) return;
    HapticFeedback.selectionClick();
    final options = List.of({15, 30, 60, 180, 300, 600, 900, 1500, 2700});
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            const ListTile(
              title: Text('Выберите время для слота'),
              subtitle: Text('Удерживайте любую кнопку сверху для изменения'),
            ),
            for (final sec in options)
              ListTile(
                title: Text(_formatSeconds(sec)),
                trailing: _presets[index] == sec ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(ctx, sec),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      setState(() => _presets[index] = picked);
      _setDuration(picked);
    }
  }


  void _adjustTime(int delta) {
    if (_isRunning) return;
    HapticFeedback.selectionClick();
    final updated = (_remainingSeconds + delta).clamp(1, 3600);
    setState(() {
      _initialSeconds = updated;
      _remainingSeconds = updated;
    });
  }

  Future<void> _pickExactTime() async {
    if (_isRunning) return;
    HapticFeedback.selectionClick();

    int selectedMin = _remainingSeconds ~/ 60;
    int selectedSec = _remainingSeconds % 60;

    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: const Text('Установить время'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${selectedMin.toString().padLeft(2, '0')}:${selectedSec.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const SizedBox(width: 55, child: Text('Мин:')),
                    Expanded(
                      child: Slider(
                        value: selectedMin.toDouble(),
                        min: 0,
                        max: 59,
                        divisions: 59,
                        onChanged: (v) => setDialogState(() => selectedMin = v.round()),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const SizedBox(width: 55, child: Text('Сек:')),
                    Expanded(
                      child: Slider(
                        value: selectedSec.toDouble(),
                        min: 0,
                        max: 59,
                        divisions: 59,
                        onChanged: (v) => setDialogState(() => selectedSec = v.round()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Отмена'),
              ),
              FilledButton(
                onPressed: () {
                  final total = selectedMin * 60 + selectedSec;
                  Navigator.of(ctx).pop(total > 0 ? total : 1);
                },
                child: const Text('Готово'),
              ),
            ],
          );
        },
      ),
    );

    if (result != null) {
      _setDuration(result);
    }
  }

  void _toggleTimer() {
    HapticFeedback.lightImpact();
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
          HapticFeedback.heavyImpact();
          _showFinishedDialog();
        }
      });
    }
  }

  void _showFinishedDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.notifications_active, size: 36),
        title: const Text('Время вышло!'),
        content: Text(
          'Таймер на ${_formatSeconds(_initialSeconds)} завершил работу.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _resetTimer();
            },
            child: const Text('Сбросить'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ОК'),
          ),
        ],
      ),
    );
  }

  void _resetTimer() {
    HapticFeedback.mediumImpact();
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
    final targetProgress =
        _initialSeconds > 0 ? _remainingSeconds / _initialSeconds : 0.0;
    final isCritical = _isRunning && _remainingSeconds <= 10;
    final activeColor =
        isCritical ? Colors.redAccent : Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AnimatedOpacity(
            opacity: _isRunning ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: _isRunning,
              child: Wrap(
                spacing: 8,
                children: List.generate(_presets.length, (i) {
                  final sec = _presets[i];
                  return GestureDetector(
                    onLongPress: () => _editPreset(i),
                    child: ActionChip(
                      label: Text(_formatSeconds(sec)),
                      tooltip: 'Удерживайте для настройки',
                      onPressed: () => _setDuration(sec),
                    ),
                  );
                }),
              ),
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 230,
                height: 230,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: targetProgress),
                  duration: const Duration(milliseconds: 300),
                  builder: (context, value, _) {
                    return CircularProgressIndicator(
                      value: value,
                      strokeWidth: 12,
                      color: activeColor,
                      backgroundColor: Colors.grey.withValues(alpha: 0.2),
                      strokeCap: StrokeCap.round,
                    );
                  },
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _isRunning ? null : _pickExactTime,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      child: Column(
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 300),
                            style: TextStyle(
                              fontSize: 50,
                              fontWeight: FontWeight.bold,
                              color: isCritical
                                  ? Colors.redAccent
                                  : Theme.of(context).colorScheme.onSurface,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                            child: Text(_formatSeconds(_remainingSeconds)),
                          ),
                          if (!_isRunning)
                            Text(
                              'нажмите для настройки',
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedOpacity(
                    opacity: _isRunning ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    child: IgnorePointer(
                      ignoring: _isRunning,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.outlined(
                            onPressed: () => _adjustTime(-10),
                            icon: const Icon(Icons.remove),
                          ),
                          const SizedBox(width: 12),
                          IconButton.outlined(
                            onPressed: () => _adjustTime(10),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                style: isCritical
                    ? FilledButton.styleFrom(backgroundColor: Colors.redAccent)
                    : null,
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

