import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/usage_tracker_service.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  final Color _bgColor = const Color(0xFF0F172A);
  final Color _cardColor = const Color(0xFF1E293B);
  final Color _cyanAccent = const Color(0xFF2DD4BF);
  final Color _purpleAccent = const Color(0xFF818CF8);
  final Color _goldAccent = const Color(0xFFFBBF24);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 24)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white70),
            onPressed: () {
              authService.logout();
            },
          )
        ],
      ),
      body: Consumer<UsageTrackerService>(
        builder: (context, tracker, child) {
          
          String tier = 'Healthy';
          Color tierColor = _cyanAccent;
          if (tracker.addictionScore > 25) { tier = 'Moderate'; tierColor = Colors.orangeAccent; }
          if (tracker.addictionScore > 50) { tier = 'High'; tierColor = Colors.redAccent; }
          if (tracker.addictionScore > 80) { tier = 'Severe'; tierColor = Colors.red; }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // User Identity Header
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [_cyanAccent, _purpleAccent]),
                      ),
                      child: const CircleAvatar(
                        radius: 54,
                        backgroundColor: Color(0xFF1E293B),
                        child: Icon(Icons.person_outline, size: 50, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(authService.user?.email?.split('@').first.toUpperCase() ?? 'USER', 
                         style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    Text(authService.user?.email ?? 'loading...', 
                         style: const TextStyle(color: Colors.white54, fontSize: 14)),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),

              // The Digital Addiction Score (Relocated & Upgraded)
              const Text('Digital Wellbeing Score', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: tierColor.withOpacity(0.3), width: 2),
                  boxShadow: [
                    BoxShadow(color: tierColor.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Current Tier', style: TextStyle(color: Colors.white54, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(tier, style: TextStyle(color: tierColor, fontSize: 32, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          const Text('Based on app limits and total usage limits.', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 100, height: 100,
                          child: CircularProgressIndicator(
                            value: tracker.addictionScore / 100,
                            backgroundColor: tierColor.withOpacity(0.1),
                            valueColor: AlwaysStoppedAnimation<Color>(tierColor),
                            strokeWidth: 10,
                          ),
                        ),
                        Text('${tracker.addictionScore}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Quick Stats Row
              Row(
                children: [
                  Expanded(child: _buildQuickStat('Banked', '${tracker.timeBankMinutes}m', Icons.account_balance_wallet, _purpleAccent)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildQuickStat('Saved Today', '+${tracker.potentialSavedTime}m', Icons.trending_down, _cyanAccent)),
                ],
              ),

              const SizedBox(height: 40),
              const Text('Achievements', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.95, // Made taller to prevent text overflow
                children: [
                  _buildAchievementTile(
                    'Guardian', 'Score < 25', 
                    Icons.shield, 
                    tracker.addictionScore <= 25, 
                    Colors.blueAccent
                  ),
                  _buildAchievementTile(
                    'Time Lord', 'Bank 60+ mins', 
                    Icons.hourglass_bottom, 
                    tracker.timeBankMinutes >= 60, 
                    _goldAccent
                  ),
                  _buildAchievementTile(
                    'Weekend Warrior', 'Spend Bonus', 
                    Icons.celebration, 
                    tracker.weekendBonusMinutes > 0, 
                    _purpleAccent
                  ),
                  _buildAchievementTile(
                    'Focus Master', 'Complete Pomodoro', 
                    Icons.psychology, 
                    false, // Placeholder for future logic
                    Colors.orangeAccent
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 16),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildAchievementTile(String title, String subtitle, IconData icon, bool isUnlocked, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnlocked ? color.withOpacity(0.1) : _cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isUnlocked ? color.withOpacity(0.5) : Colors.transparent, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: isUnlocked ? color : Colors.white24),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center, maxLines: 2, style: TextStyle(color: isUnlocked ? Colors.white : Colors.white54, fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }
}
