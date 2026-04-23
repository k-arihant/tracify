import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/usage_tracker_service.dart';

class StudyModeScreen extends StatefulWidget {
  const StudyModeScreen({super.key});

  @override
  State<StudyModeScreen> createState() => _StudyModeScreenState();
}

class _StudyModeScreenState extends State<StudyModeScreen> {
  final Color _bgColor = const Color(0xFF0F172A);
  final Color _cardColor = const Color(0xFF1E293B);
  final Color _accentColor = const Color(0xFFF97316); // Vibrant Orange

  int _tempStudyMins = 80;
  int _tempBreakMins = 20;
  int _tempCycles = 2;

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Study Mode', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<UsageTrackerService>(
        builder: (context, tracker, child) {
          if (tracker.isPomodoroActive) {
            return _buildActiveSession(tracker);
          } else {
            return _buildConfiguration(tracker);
          }
        },
      ),
    );
  }

  Widget _buildConfiguration(UsageTrackerService tracker) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.psychology, size: 80, color: Color(0xFFF97316)),
        const SizedBox(height: 16),
        const Text(
          "Set Your Focus Parameters",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          "Your phone will be strictly blocked during focus times, and unblocked during breaks.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, fontSize: 14),
        ),
        const SizedBox(height: 40),

        // Focus Duration
        _buildConfigSlider(
          title: "Focus Duration",
          value: _tempStudyMins.toDouble(),
          min: 10, max: 120, divisions: 22,
          unit: "mins",
          onChanged: (val) => setState(() => _tempStudyMins = val.toInt()),
          icon: Icons.timer,
          color: _accentColor,
        ),
        const SizedBox(height: 24),

        // Break Duration
        _buildConfigSlider(
          title: "Break Duration",
          value: _tempBreakMins.toDouble(),
          min: 5, max: 60, divisions: 11,
          unit: "mins",
          onChanged: (val) => setState(() => _tempBreakMins = val.toInt()),
          icon: Icons.coffee,
          color: Colors.tealAccent,
        ),
        const SizedBox(height: 24),

        // Cycles
        _buildConfigSlider(
          title: "Number of Cycles",
          value: _tempCycles.toDouble(),
          min: 1, max: 10, divisions: 9,
          unit: "times",
          onChanged: (val) => setState(() => _tempCycles = val.toInt()),
          icon: Icons.repeat,
          color: Colors.purpleAccent,
        ),
        const SizedBox(height: 48),

        SizedBox(
          height: 60,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _accentColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            onPressed: () {
              tracker.setPomodoroSettings(_tempStudyMins, _tempBreakMins, _tempCycles);
              tracker.startStudyMode();
            },
            child: const Text("START FOCUS SESSION", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          ),
        ),
      ],
    );
  }

  Widget _buildConfigSlider({
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String unit,
    required ValueChanged<double> onChanged,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text("${value.toInt()} $unit", style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: color,
            inactiveColor: Colors.white12,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSession(UsageTrackerService tracker) {
    bool isBreak = tracker.isBreakPhase;
    Color phaseColor = isBreak ? Colors.tealAccent : _accentColor;
    String phaseText = isBreak ? "BREAK TIME" : "FOCUS PHASE";
    String subtitle = isBreak 
        ? "Apps are unblocked! Relax for a bit." 
        : "Cycle ${tracker.currentCycle} of ${tracker.totalCycles} • Apps Blocked";

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: phaseColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: phaseColor.withOpacity(0.5)),
              ),
              child: Text(phaseText, style: TextStyle(color: phaseColor, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
            ),
            const SizedBox(height: 16),
            Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 64),
            
            // Massive Clock
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 300,
                  height: 300,
                  child: CircularProgressIndicator(
                    value: tracker.pomodoroSecondsLeft / (isBreak ? tracker.breakMinutes * 60 : tracker.studyMinutes * 60),
                    strokeWidth: 12,
                    backgroundColor: _cardColor,
                    valueColor: AlwaysStoppedAnimation<Color>(phaseColor),
                  ),
                ),
                Text(
                  _formatTime(tracker.pomodoroSecondsLeft),
                  style: const TextStyle(color: Colors.white, fontSize: 72, fontWeight: FontWeight.w900, fontFeatures: [FontFeature.tabularFigures()]),
                ),
              ],
            ),
            const SizedBox(height: 80),
            
            OutlinedButton.icon(
              icon: const Icon(Icons.stop),
              label: const Text("END SESSION EARLY"),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: _cardColor,
                    title: const Text("End Session?", style: TextStyle(color: Colors.white)),
                    content: const Text("This will abort your current study cycles and unblock all apps immediately.", style: TextStyle(color: Colors.white70)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
                        onPressed: () {
                          tracker.stopPomodoro();
                          Navigator.pop(ctx);
                        }, 
                        child: const Text("End Session")
                      ),
                    ],
                  )
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
