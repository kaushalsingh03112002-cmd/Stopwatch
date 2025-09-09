import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const AiStopwatchApp());
}

class AiStopwatchApp extends StatefulWidget {
  const AiStopwatchApp({super.key});

  @override
  State<AiStopwatchApp> createState() => _AiStopwatchAppState();
}

class _AiStopwatchAppState extends State<AiStopwatchApp> {
  bool _isDark = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stopwatch',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: _isDark ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: StopwatchScreen(
        isDark: _isDark,
        onToggleTheme: () {
          setState(() {
            _isDark = !_isDark;
          });
        },
      ),
    );
  }
}

class StopwatchScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const StopwatchScreen({super.key, required this.isDark, required this.onToggleTheme});

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen>
    with SingleTickerProviderStateMixin {
  late Stopwatch _stopwatch;
  late Timer _timer;
  String _displayTime = "00:00.000";

  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  List<String> laps = [];

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch();
    _timer = Timer.periodic(const Duration(milliseconds: 30), _update);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  void _update(Timer timer) {
    if (_stopwatch.isRunning) {
      setState(() {
        _displayTime = _formatTime(_stopwatch.elapsed);
      });
    }
  }

  String _formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String threeDigits(int n) => n.toString().padLeft(3, '0');

    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    final milliseconds = threeDigits(duration.inMilliseconds.remainder(1000));

    return "$minutes:$seconds.$milliseconds";
  }

  void _startStop() {
    setState(() {
      if (_stopwatch.isRunning) {
        _stopwatch.stop();
      } else {
        _stopwatch.start();
      }
    });
  }

  void _reset() {
    setState(() {
      _stopwatch.reset();
      _displayTime = "00:00.000";
      laps.clear();
    });
  }

  void _lap() {
    if (_stopwatch.isRunning) {
      setState(() {
        laps.insert(0, _displayTime);
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stopwatch"),
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.wb_sunny : Icons.nightlight_round),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: widget.isDark
                ? [Colors.black, Colors.deepPurple]
                : [Colors.white, Colors.deepPurple.shade100],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              ScaleTransition(
                scale: _pulseAnimation,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.deepPurpleAccent,
                  child: Icon(
                    _stopwatch.isRunning ? Icons.bolt : Icons.bolt_outlined,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                _displayTime,
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _startStop,
                    child: Text(_stopwatch.isRunning ? "Pause" : "Start"),
                  ),
                  const SizedBox(width: 15),
                  ElevatedButton(
                    onPressed: _reset,
                    child: const Text("Reset"),
                  ),
                  const SizedBox(width: 15),
                  ElevatedButton(
                    onPressed: _lap,
                    child: const Text("Lap"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: laps.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(
                        "Lap ${laps.length - index}",
                        style: TextStyle(
                          color: widget.isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      trailing: Text(
                        laps[index],
                        style: TextStyle(
                          color:
                          widget.isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
