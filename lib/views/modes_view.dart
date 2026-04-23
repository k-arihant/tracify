import 'package:flutter/material.dart';

class ModesView extends StatefulWidget {
  const ModesView({super.key});

  @override
  State<ModesView> createState() => _ModesViewState();
}

class _ModesViewState extends State<ModesView> {
  double _studyDuration = 120;
  double _breakDuration = 20;
  int _repeatCycles = 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1C29),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Study Mode',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Timer Display Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 60),
              decoration: BoxDecoration(
                color: const Color(0xFF222539),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                children: [
                  Text(
                    'STUDY PHASE',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      letterSpacing: 2,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '25:00',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 84,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            // Session Settings
            Align(
              alignment: Alignment.centerLeft,
              child: const Text(
                'Session Settings',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 32),
            _buildSliderSetting(
              'Study Duration',
              _studyDuration,
              180,
              (val) => setState(() => _studyDuration = val),
            ),
            const SizedBox(height: 32),
            _buildSliderSetting(
              'Break Duration',
              _breakDuration,
              60,
              (val) => setState(() => _breakDuration = val),
            ),
            const SizedBox(height: 32),
            _buildCycleSetting(),
            const SizedBox(height: 48),
            // Start Button
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC5CAE9),
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                'START STUDY SESSION',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderSetting(String label, double value, double max, Function(double) onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 15)),
            Text(
              '${value.toInt()} min',
              style: const TextStyle(color: Color(0xFFC5CAE9), fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 2,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: const Color(0xFF7E57C2),
            inactiveTrackColor: Colors.white10,
            thumbColor: const Color(0xFFC5CAE9),
          ),
          child: Slider(
            value: value,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildCycleSetting() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Repeat Cycles', style: TextStyle(color: Colors.white70, fontSize: 15)),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.white54),
              onPressed: () => setState(() => _repeatCycles = _repeatCycles > 1 ? _repeatCycles - 1 : 1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '$_repeatCycles',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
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
