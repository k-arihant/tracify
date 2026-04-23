import 'package:flutter/material.dart';

class ModesScreen extends StatefulWidget {
  const ModesScreen({super.key});

  @override
  State<ModesScreen> createState() => _ModesScreenState();
}

class _ModesScreenState extends State<ModesScreen> {
  double _studyDuration = 25;
  double _breakDuration = 5;
  int _repeatCycles = 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () {}),
        title: const Text('Study Mode', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildTimerDisplay(),
            const SizedBox(height: 40),
            _buildSettingsSection(),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC5CAE9),
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('START STUDY SESSION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerDisplay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      decoration: BoxDecoration(
        color: const Color(0xFF222539),
        borderRadius: BorderRadius.circular(32),
      ),
      child: const Column(
        children: [
          Text('STUDY PHASE', style: TextStyle(color: Colors.white54, letterSpacing: 2, fontSize: 12)),
          SizedBox(height: 20),
          Text('25:00', style: TextStyle(color: Colors.white, fontSize: 80, fontWeight: FontWeight.w300)),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Session Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        _buildSliderSetting('Study Duration', _studyDuration, 120, (v) => setState(() => _studyDuration = v)),
        const SizedBox(height: 24),
        _buildSliderSetting('Break Duration', _breakDuration, 30, (v) => setState(() => _breakDuration = v)),
        const SizedBox(height: 24),
        _buildCycleSetting(),
      ],
    );
  }

  Widget _buildSliderSetting(String label, double value, double max, Function(double) onChange) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70)),
            Text('${value.toInt()} min', style: const TextStyle(color: Color(0xFF7E57C2), fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: value,
          max: max,
          divisions: max.toInt(),
          activeColor: const Color(0xFF7E57C2),
          inactiveColor: Colors.white10,
          onChanged: onChange,
        ),
      ],
    );
  }

  Widget _buildCycleSetting() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Repeat Cycles', style: TextStyle(color: Colors.white70)),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.white54),
              onPressed: () => setState(() => _repeatCycles = _repeatCycles > 1 ? _repeatCycles - 1 : 1),
            ),
            Text('$_repeatCycles', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: Colors.white54),
              onPressed: () => setState(() => _repeatCycles++),
            ),
          ],
        ),
      ],
    );
  }
}
