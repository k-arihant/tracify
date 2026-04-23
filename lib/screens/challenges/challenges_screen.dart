import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';
import '../../services/usage_tracker_service.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  final Color _bgColor = const Color(0xFF0F172A);
  final Color _cardColor = const Color(0xFF1E293B);
  final Color _cyanAccent = const Color(0xFF2DD4BF);
  final Color _purpleAccent = const Color(0xFF818CF8);
  final Color _goldAccent = const Color(0xFFFBBF24);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Challenges & Limits', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 24)),
      ),
      body: Consumer<UsageTrackerService>(
        builder: (context, tracker, child) {
          final appsWithLimits = tracker.allApps.where((app) => app.limitMinutes != null && app.limitMinutes! > 0).toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (tracker.needsAccessibilityPermission) ...[
                _buildAccessibilityWarning(context, tracker),
                const SizedBox(height: 20),
              ],
              
              // 1. Time Bank Card
              _buildTimeBankCard(context, tracker),
              const SizedBox(height: 24),
              
              // 2. Screen Time Goal Setter
              _buildDailyGoalCard(context, tracker),
              const SizedBox(height: 32),

              // 3. App Limits Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Active App Limits', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: Icon(Icons.add_circle, color: _cyanAccent, size: 28),
                    onPressed: () => _showAddLimitModal(context, tracker),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              if (appsWithLimits.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: _cardColor, borderRadius: BorderRadius.circular(20)),
                  child: const Center(
                    child: Text("No active app limits. Tap + to add one.", style: TextStyle(color: Colors.white54)),
                  ),
                )
              else
                ...appsWithLimits.map((app) => _buildLimitTile(context, app, tracker)).toList(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAccessibilityWarning(BuildContext context, UsageTrackerService tracker) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 32),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("App Blocker Disabled", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 4),
                Text("Enable Accessibility permission to block apps.", style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => tracker.requestAccessibilityPermission(),
            child: const Text("Enable"),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeBankCard(BuildContext context, UsageTrackerService tracker) {
    return GestureDetector(
      onTap: () => _showTimeSavedBreakdown(context, tracker),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [_purpleAccent.withOpacity(0.8), _purpleAccent.withOpacity(0.4)]),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(color: _purpleAccent.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.account_balance_wallet, color: Colors.white, size: 28),
                    SizedBox(width: 12),
                    Text('Time Bank', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                  ],
                ),
                Icon(Icons.info_outline, color: Colors.white.withOpacity(0.7)),
              ],
            ),
            const SizedBox(height: 20),
            Text('${tracker.timeBankMinutes}m', style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
            const Text('Total Time Saved', style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 24),
            
            if (tracker.potentialSavedTime > 0)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(16)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('+${tracker.potentialSavedTime}m saved today', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: _purpleAccent, minimumSize: const Size(80, 36)),
                      onPressed: () {
                        tracker.claimSavedTime();
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Time added to Bank! 🏦'), backgroundColor: Colors.green));
                      },
                      child: const Text('Claim'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showTimeSavedBreakdown(BuildContext context, UsageTrackerService tracker) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _bgColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) {
        final list = tracker.savedTimePerApp;
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 24),
              const Text("Time Saved by App", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text("Apps that you used less than their configured limit.", style: TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(height: 24),
              if (list.isEmpty)
                const Center(child: Text("No time saved yet. Keep restricting usage!", style: TextStyle(color: Colors.white54)))
              else
                ...list.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: _cardColor, borderRadius: BorderRadius.circular(10)),
                          clipBehavior: Clip.antiAlias,
                          child: item['iconBytes'] != null ? Image.memory(item['iconBytes'] as Uint8List, fit: BoxFit.cover) : const Icon(Icons.android, color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                        Expanded(child: Text(item['appName'] as String, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500))),
                        Text("+${item['savedMinutes']}m", style: TextStyle(color: _cyanAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                }).toList(),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDailyGoalCard(BuildContext context, UsageTrackerService tracker) {
    int h = tracker.dailyGoalMinutes ~/ 60;
    int m = tracker.dailyGoalMinutes % 60;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Screen Time Goal', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Set your maximum allowed daily usage.', style: TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$h h $m m', style: TextStyle(color: _cyanAccent, fontSize: 32, fontWeight: FontWeight.bold)),
              Container(
                decoration: BoxDecoration(color: _cyanAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: IconButton(
                  icon: Icon(Icons.edit, color: _cyanAccent),
                  onPressed: () => _showGoalSetter(context, tracker),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  void _showGoalSetter(BuildContext context, UsageTrackerService tracker) {
    double tempGoal = tracker.dailyGoalMinutes.toDouble();
    showModalBottomSheet(
      context: context,
      backgroundColor: _bgColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Adjust Daily Goal", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 32),
                  Center(
                    child: Text("${tempGoal ~/ 60}h ${(tempGoal % 60).toInt()}m", style: TextStyle(color: _cyanAccent, fontSize: 40, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 24),
                  Slider(
                    value: tempGoal,
                    min: 30,
                    max: 720, // 12 hours max
                    divisions: 46, // 15 min increments
                    activeColor: _cyanAccent,
                    onChanged: (val) {
                      setState(() { tempGoal = val; });
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: _cyanAccent, foregroundColor: _bgColor),
                      onPressed: () {
                        tracker.updateDailyGoal(tempGoal.toInt());
                        Navigator.pop(context);
                      },
                      child: const Text("Save Goal", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          }
        );
      },
    );
  }

  void _showAddLimitModal(BuildContext context, UsageTrackerService tracker) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _bgColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) {
        final allApps = tracker.allApps;
        return Padding(
          padding: EdgeInsets.only(top: 24, left: 24, right: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Select App to Limit", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              SizedBox(
                height: 300,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: allApps.length,
                  itemBuilder: (context, index) {
                    final app = allApps[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: _cardColor, borderRadius: BorderRadius.circular(10)),
                        clipBehavior: Clip.antiAlias,
                        child: app.iconBytes != null ? Image.memory(app.iconBytes!, fit: BoxFit.cover) : const Icon(Icons.android, color: Colors.white),
                      ),
                      title: Text(app.appName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                      trailing: Icon(Icons.chevron_right, color: Colors.white54),
                      onTap: () {
                        Navigator.pop(context);
                        _showLimitSetter(context, tracker, app);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLimitSetter(BuildContext context, UsageTrackerService tracker, dynamic app) {
    double tempLimit = app.limitMinutes != null && app.limitMinutes! > 0 ? app.limitMinutes!.toDouble() : 30.0;
    showModalBottomSheet(
      context: context,
      backgroundColor: _bgColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(color: _cardColor, borderRadius: BorderRadius.circular(8)),
                        clipBehavior: Clip.antiAlias,
                        child: app.iconBytes != null ? Image.memory(app.iconBytes!, fit: BoxFit.cover) : const Icon(Icons.android, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Text("Limit ${app.appName}", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: Text("${tempLimit ~/ 60}h ${(tempLimit % 60).toInt()}m", style: TextStyle(color: _redAccent, fontSize: 40, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 24),
                  Slider(
                    value: tempLimit,
                    min: 0,
                    max: 240, // 4 hours max for single app
                    divisions: 48, // 5 min increments
                    activeColor: _redAccent,
                    onChanged: (val) {
                      setState(() { tempLimit = val; });
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (app.limitMinutes != null && app.limitMinutes! > 0)
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white24), minimumSize: const Size(0, 50)),
                            onPressed: () {
                              tracker.setAppLimit(app.packageName, 0); // 0 means remove limit
                              Navigator.pop(context);
                            },
                            child: const Text("Remove"),
                          ),
                        ),
                      if (app.limitMinutes != null && app.limitMinutes! > 0)
                        const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: _redAccent, minimumSize: const Size(0, 50)),
                          onPressed: () {
                            if (tempLimit > 0) {
                              tracker.setAppLimit(app.packageName, tempLimit.toInt());
                            } else {
                              tracker.setAppLimit(app.packageName, 0);
                            }
                            Navigator.pop(context);
                          },
                          child: const Text("Save Limit", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          }
        );
      },
    );
  }

  Widget _buildLimitTile(BuildContext context, dynamic app, UsageTrackerService tracker) {
    int limit = app.limitMinutes!;
    double progress = (app.usageMinutes / limit).clamp(0.0, 1.0);
    Color progressColor = progress > 0.8 ? _redAccent : _cyanAccent;

    return GestureDetector(
      onTap: () => _showLimitSetter(context, tracker, app),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                  clipBehavior: Clip.antiAlias,
                  child: app.iconBytes != null ? Image.memory(app.iconBytes!, fit: BoxFit.cover) : const Icon(Icons.android, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(app.appName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('${app.usageMinutes}m / ${limit}m used', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: progressColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Text('${(progress * 100).toInt()}%', style: TextStyle(color: progressColor, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withOpacity(0.05),
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  final Color _redAccent = const Color(0xFFEF4444);
}
