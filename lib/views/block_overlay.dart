import 'dart:async';
import 'package:flutter/material.dart';

class BlockOverlay extends StatefulWidget {
  final String appName;
  final String timeSaved;

  const BlockOverlay({
    super.key,
    required this.appName,
    required this.timeSaved,
  });

  @override
  State<BlockOverlay> createState() => _BlockOverlayState();
}

class _BlockOverlayState extends State<BlockOverlay> {
  int _cooldownSeconds = 300; // 5 minutes
  bool _isBypassAvailable = true;
  Timer? _timer;

  void _startCooldown() {
    setState(() {
      _isBypassAvailable = false;
      _cooldownSeconds = 300;
    });
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_cooldownSeconds > 0) {
        setState(() => _cooldownSeconds--);
      } else {
        setState(() => _isBypassAvailable = true);
        _timer?.cancel();
      }
    });
  }

  String _formatDuration(int seconds) {
    int m = seconds ~/ 60;
    int s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Using WillPopScope/PopScope to make it non-dismissible
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1C29),
        body: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 40),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFFD32F2F).withOpacity(0.8),
                const Color(0xFF1A1C29),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_clock_rounded, size: 100, color: Colors.white),
              const SizedBox(height: 40),
              Text(
                '${widget.appName} Limit Reached',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: [
                    const Text('TIME SAVED TODAY', style: TextStyle(color: Colors.white54, letterSpacing: 1.5, fontSize: 12)),
                    const SizedBox(height: 8),
                    Text(widget.timeSaved, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                '“The secret of getting ahead is getting started.”',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 18, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 10),
              const Text('- Mark Twain', style: TextStyle(color: Colors.white38, fontSize: 14)),
              const SizedBox(height: 60),
              ElevatedButton(
                onPressed: _isBypassAvailable ? _startCooldown : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isBypassAvailable ? Colors.white : Colors.white10,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  _isBypassAvailable ? 'EMERGENCY BYPASS (5 MIN)' : 'COOLDOWN: ${_formatDuration(_cooldownSeconds)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.of(context).pop(), // In a real system, this would close the overlay
                child: const Text('Back to Home', style: TextStyle(color: Colors.white54)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
