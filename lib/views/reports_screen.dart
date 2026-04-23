import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/stats_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1C29),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Reports & Analytics', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
      body: Consumer<StatsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.barChartData.isEmpty) {
             return const Center(child: CircularProgressIndicator(color: Color(0xFFFF0000)));
          }
          return Column(
            children: [
              _buildViewSwitcher(provider),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildUsageCard(provider),
                      const SizedBox(height: 20),
                      _buildGlassmorphicInsightCard(provider),
                      const SizedBox(height: 30),
                      const Text('App Categories', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      _buildPieChartCard(provider),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildViewSwitcher(StatsProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
           color: const Color(0xFF222539),
           borderRadius: BorderRadius.circular(12),
        ),
        child: CupertinoSlidingSegmentedControl<StatsViewType>(
          backgroundColor: Colors.transparent,
          thumbColor: const Color(0xFF3F51B5), // Indigo thumb
          groupValue: provider.currentView,
          onValueChanged: (StatsViewType? value) {
            if (value != null) provider.setViewType(value);
          },
          children: {
            StatsViewType.daily: _buildSegmentText('Daily', provider.currentView == StatsViewType.daily),
            StatsViewType.weekly: _buildSegmentText('Weekly', provider.currentView == StatsViewType.weekly),
            StatsViewType.monthly: _buildSegmentText('Monthly', provider.currentView == StatsViewType.monthly),
          },
        ),
      ),
    );
  }

  Widget _buildSegmentText(String text, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white54,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildUsageCard(StatsProvider provider) {
    double maxVal = 0;
    for (var val in provider.barChartData) {
      if (val > maxVal) maxVal = val;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF222539),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Usage Trend (Hours)', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxVal == 0 ? 10 : maxVal * 1.2,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (provider.currentView == StatsViewType.daily) {
                           const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                           if (value.toInt() >= 0 && value.toInt() < days.length) {
                             return Text(days[value.toInt()], style: const TextStyle(color: Colors.white54, fontSize: 12));
                           }
                        } else if (provider.currentView == StatsViewType.weekly) {
                           return Text('W${value.toInt() + 1}', style: const TextStyle(color: Colors.white54, fontSize: 12));
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: provider.barChartData.asMap().entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF0000), Color(0xFF3F51B5)], // Red to Indigo Gradient
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        width: 16,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassmorphicInsightCard(StatsProvider provider) {
     bool isUp = provider.insightIsUp;
     String directionText = isUp ? "up" : "down";
     Color insightColor = isUp ? const Color(0xFFFF0000) : Colors.greenAccent;
     IconData insightIcon = isUp ? Icons.trending_up : Icons.trending_down;

     return ClipRRect(
       borderRadius: BorderRadius.circular(20),
       child: BackdropFilter(
         filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
         child: Container(
           padding: const EdgeInsets.all(20),
           decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05), // Semi-transparent glass effect
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.5),
           ),
           child: Row(
             children: [
                Container(
                   padding: const EdgeInsets.all(12),
                   decoration: BoxDecoration(
                      color: insightColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                   ),
                   child: Icon(insightIcon, color: insightColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                   child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         const Text("Usage Insights", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                         const SizedBox(height: 4),
                         Text(
                            "Your usage is $directionText ${provider.insightPercentage.toStringAsFixed(1)}% from yesterday.",
                            style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                         )
                      ]
                   )
                )
             ],
           ),
         ),
       ),
     );
  }

  Widget _buildPieChartCard(StatsProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF222539),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          SizedBox(
            height: 140,
            width: 140,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 40,
                sections: provider.pieChartData.entries.map((e) {
                  return PieChartSectionData(
                    color: _getColorForCategory(e.key),
                    value: e.value,
                    title: '',
                    radius: 16,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 30),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: provider.pieChartData.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Container(width: 12, height: 12, decoration: BoxDecoration(color: _getColorForCategory(e.key), borderRadius: BorderRadius.circular(4))),
                      const SizedBox(width: 10),
                      Expanded(child: Text(e.key, style: const TextStyle(color: Colors.white70, fontSize: 13), overflow: TextOverflow.ellipsis)),
                      Text('${e.value.toInt()}%', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorForCategory(String category) {
    switch (category) {
      case 'Social': return const Color(0xFF3F51B5); // Indigo
      case 'Study': return const Color(0xFF4CAF50); // Green
      case 'Entertainment': return const Color(0xFFFF0000); // Red
      case 'Others': return const Color(0xFF9E9E9E);
      default: return Colors.white12;
    }
  }
}
