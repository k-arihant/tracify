import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/usage_tracker_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UsageTrackerService>(
      builder: (context, tracker, child) {
        int percentage = 0;
        if (tracker.dailyGoalMinutes > 0) {
          percentage = ((tracker.totalUsageMinutes / tracker.dailyGoalMinutes) * 100).toInt().clamp(0, 100);
        }

        return Scaffold(
          backgroundColor: const Color(0xFF0F172A), // Premium Dark
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white)),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                onPressed: () => tracker.fetchLiveUsageStats(),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => tracker.fetchLiveUsageStats(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryCard(tracker, percentage),
                  const SizedBox(height: 20),
                  
                  // Addiction Score & Time Bank
                  Row(
                    children: [
                      Expanded(child: _buildMiniStatCard("Health Score", "${tracker.addictionScore}/100", Icons.favorite, Colors.tealAccent)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildMiniStatCard("Time Bank", "${tracker.timeBankMinutes}m", Icons.account_balance_wallet, Colors.amberAccent)),
                    ],
                  ),
                  
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Live Usage', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                      TextButton(
                        onPressed: () {},
                        child: const Text('View All', style: TextStyle(color: Colors.white54)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (tracker.allApps.isEmpty)
                    const Center(child: Text('Gathering usage data...', style: TextStyle(color: Colors.white54)))
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: tracker.topApps.length > 5 ? 5 : tracker.topApps.length,
                      itemBuilder: (context, index) {
                        final app = tracker.topApps[index];
                        return _buildAppUsageItem(app, tracker.totalUsageMinutes);
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatTime(int totalMinutes) {
    int hours = totalMinutes ~/ 60;
    int minutes = totalMinutes % 60;
    return '${hours}h ${minutes}m';
  }

    return Scaffold(
      backgroundColor: const Color(0xFF1A1C29),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
            onPressed: _fetchUsageData, // Refresh button
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchUsageData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRedSummaryCard(_totalUsageMinutes, percentage),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Top Usage', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  TextButton(
                    onPressed: () {},
                    child: const Text('View All', style: TextStyle(color: Colors.white54)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_usageList.isEmpty)
                const Center(child: Text('No usage data found', style: TextStyle(color: Colors.white54)))
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _usageList.length > 5 ? 5 : _usageList.length,
                  itemBuilder: (context, index) {
                    final app = _usageList[index];
                    return _buildAppUsageItem(app);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(UsageTrackerService tracker, int percentage) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEF4444).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Today', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(_formatTime(tracker.totalUsageMinutes), style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
                ],
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 80,
                    width: 80,
                    child: CircularProgressIndicator(
                      value: percentage / 100,
                      strokeWidth: 8,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  Text('$percentage%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryStat(Icons.flag_rounded, 'Goal', _formatTime(tracker.dailyGoalMinutes)),
              _buildSummaryStat(Icons.bolt_rounded, 'Limit', tracker.totalUsageMinutes > tracker.dailyGoalMinutes ? 'Exceeded' : 'Safe'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStatCard(String title, String value, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _buildAppUsageItem(AppUsageInfo app, int totalMinutes) {
    double appProgress = totalMinutes > 0 ? (app.usageMinutes / totalMinutes).clamp(0.0, 1.0) : 0.0;
    int appPercentage = (appProgress * 100).toInt();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: app.iconBytes != null && app.iconBytes!.isNotEmpty
                ? Image.memory(app.iconBytes!, fit: BoxFit.cover)
                : const Icon(Icons.android, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(app.appName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                Text('${app.usageMinutes}m used', style: const TextStyle(color: Colors.white54, fontSize: 13)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$appPercentage%', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              SizedBox(
                width: 60,
                child: LinearProgressIndicator(
                  value: appProgress,
                  backgroundColor: Colors.white.withOpacity(0.05),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF818CF8)),
                  minHeight: 4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
