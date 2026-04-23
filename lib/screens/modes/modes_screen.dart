import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/usage_tracker_service.dart';
import 'study_mode_screen.dart';

class ModesScreen extends StatefulWidget {
  const ModesScreen({super.key});

  @override
  State<ModesScreen> createState() => _ModesScreenState();
}

class _ModesScreenState extends State<ModesScreen> {
  final Color _bgColor = const Color(0xFF0F172A);
  final Color _cardColor = const Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Focus Modes', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 24)),
      ),
      body: Consumer<UsageTrackerService>(
        builder: (context, tracker, child) {
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text("Select a mode to transform how your phone behaves.", style: TextStyle(color: Colors.white54, fontSize: 16)),
              const SizedBox(height: 32),

              // Study Mode Card
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const StudyModeScreen()));
                },
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF97316), Color(0xFFEA580C)], // Vibrant Orange
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFFF97316).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(Icons.psychology, size: 48, color: Colors.white),
                          if (tracker.isPomodoroActive)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                              child: const Row(
                                children: [
                                  Icon(Icons.circle, color: Colors.greenAccent, size: 10),
                                  SizedBox(width: 6),
                                  Text("ACTIVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                ],
                              ),
                            )
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text('Study Mode', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                        'Strict focus blocks. Unblock your phone only during structured break intervals.',
                        style: TextStyle(color: Colors.white70, fontSize: 15),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Text("Configure Timer", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                        ],
                      )
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Bedtime Mode Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Icon(Icons.bedtime, size: 48, color: Color(0xFF818CF8)), // Indigo
                        Switch(
                          value: tracker.isBedtimeActive,
                          activeColor: const Color(0xFF818CF8),
                          onChanged: (val) {
                            tracker.toggleBedtimeMode(val);
                          },
                        )
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Bedtime Mode', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text(
                      'Automatically block distracting apps and enforce screen-off time when it gets late.',
                      style: TextStyle(color: Colors.white54, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
