import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:typed_data';
import '../../services/usage_tracker_service.dart';
import 'package:intl/intl.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final Color _bgColor = const Color(0xFF0F172A);
  final Color _cardColor = const Color(0xFF1E293B);
  final Color _cyanAccent = const Color(0xFF2DD4BF);
  final Color _redAccent = const Color(0xFFEF4444);
  final Color _purpleAccent = const Color(0xFF818CF8);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        title: const Text('Statistics', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          indicatorColor: _purpleAccent,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          tabs: const [
            Tab(text: 'Daily'),
            Tab(text: 'Weekly'),
            Tab(text: 'Monthly'),
          ],
        ),
      ),
      body: Consumer<UsageTrackerService>(
        builder: (context, tracker, child) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildDailyTab(context, tracker),
              _buildWeeklyTab(context, tracker),
              _buildMonthlyTab(context, tracker),
            ],
          );
        },
      ),
    );
  }

  // =========================================================================
  // DAILY TAB
  // =========================================================================
  Widget _buildDailyTab(BuildContext context, UsageTrackerService tracker) {
    int maxUsage = 1;
    if (tracker.hourlyUsage.isNotEmpty) {
      maxUsage = tracker.hourlyUsage.reduce((a, b) => a > b ? a : b);
      if (maxUsage < 60) maxUsage = 60; // minimum scale
    }
    
    int currentHour = DateTime.now().hour;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Usage Timeline', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          height: 220,
          padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(24),
          ),
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceBetween,
              maxY: maxUsage.toDouble(),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final h = value.toInt();
                      if (h == 0) return _buildXAxisLabel('0a', true);
                      if (h == 6) return _buildXAxisLabel('6a', true);
                      if (h == 12) return _buildXAxisLabel('12a', true);
                      if (h == 18) return _buildXAxisLabel('6p', true);
                      
                      // Show dots for other hours if needed, or hide to match design
                      if (h == 9 || h == 15 || h == 21) return _buildXAxisLabel('.', false);
                      
                      return const SizedBox.shrink();
                    },
                    reservedSize: 30,
                  ),
                ),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(24, (index) {
                final usage = tracker.hourlyUsage[index];
                final isCurrent = index == currentHour;
                
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: usage.toDouble(),
                      color: isCurrent ? _redAccent : _purpleAccent.withOpacity(0.8),
                      width: 6,
                      borderRadius: BorderRadius.circular(4),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: maxUsage.toDouble(),
                        color: Colors.transparent,
                      )
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
        
        const SizedBox(height: 32),
        const Text('App Breakdown', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        
        if (tracker.allApps.isEmpty)
           const Center(child: Text("No data available yet.", style: TextStyle(color: Colors.white54))),
           
        ...tracker.topApps.take(5).map((app) => _buildAppBreakdownCard(app)).toList(),
      ],
    );
  }

  Widget _buildXAxisLabel(String text, bool isText) {
    if (isText) {
      return Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Text(text, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.only(top: 14.0),
        child: Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle)),
      );
    }
  }

  Widget _buildAppBreakdownCard(AppUsageInfo app) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white.withOpacity(0.05),
            ),
            clipBehavior: Clip.antiAlias,
            child: app.iconBytes != null && app.iconBytes!.isNotEmpty
                ? Image.memory(app.iconBytes!, fit: BoxFit.cover)
                : const Icon(Icons.android, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(app.appName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          ),
          Text('${app.usageMinutes}m', style: TextStyle(color: _purpleAccent, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // =========================================================================
  // WEEKLY TAB
  // =========================================================================
  Widget _buildWeeklyTab(BuildContext context, UsageTrackerService tracker) {
    double sum = tracker.weeklyTotals.fold(0.0, (prev, element) => prev + element);
    int totalH = sum ~/ 60;
    int totalM = (sum % 60).toInt();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Weekly Usage', style: TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(height: 8),
              Text('$totalH h $totalM m', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              
              const SizedBox(height: 32),
              SizedBox(
                height: 160,
                child: Builder(
                  builder: (context) {
                    double maxVal = tracker.weeklyTotals.reduce((a, b) => a > b ? a : b);
                    if (maxVal < 60) maxVal = 60;
                    
                    return BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceBetween,
                        maxY: maxVal, // Dynamically set to max usage to prevent out-of-bounds
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(days[value.toInt() % 7], style: const TextStyle(color: Colors.white54, fontSize: 12)),
                            );
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        tooltipBgColor: Colors.black87,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          return BarTooltipItem(
                            '${rod.toY.toInt()} m',
                            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          );
                        },
                      ),
                      touchCallback: (FlTouchEvent event, barTouchResponse) {
                        if (event.isInterestedForInteractions && barTouchResponse != null && barTouchResponse.spot != null) {
                          int index = barTouchResponse.spot!.touchedBarGroupIndex;
                          if (tracker.selectedHistoricalDayIndex != index) {
                            tracker.fetchHistoricalDay(index);
                          }
                        }
                      },
                    ),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: _buildWeeklyBarGroups(tracker, maxVal),
                  ),
                );
              }),
              ),
              
              const SizedBox(height: 24),
              Divider(color: Colors.white.withOpacity(0.1)),
              const SizedBox(height: 16),
              
              Text(
                tracker.selectedHistoricalDayIndex == null ? 'Top Apps This Week' : 'Top Apps on ${_getDayName(tracker.selectedHistoricalDayIndex!)}',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 12),
              
              if (tracker.selectedHistoricalApps.isEmpty && tracker.selectedHistoricalDayIndex != null)
                const Text("No data available for this day.", style: TextStyle(color: Colors.white54))
              else if (tracker.selectedHistoricalApps.isNotEmpty)
                ...tracker.selectedHistoricalApps.take(4).map((app) => _buildWeeklyAppRow(app)).toList()
              else
                ...tracker.topApps.take(4).map((app) => _buildWeeklyAppRow(app)).toList(),
                
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () {},
                  child: const Text('View all statistics', style: TextStyle(color: Colors.white54)),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 32),
        const Text('Weekly Summary', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Average Daily Usage", style: TextStyle(color: Colors.white70, fontSize: 16)),
              Text("${(totalH / 7).toStringAsFixed(1)} h", style: TextStyle(color: _cyanAccent, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        )
      ],
    );
  }

  String _getDayName(int index) {
    const days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    return days[index % 7];
  }

  List<BarChartGroupData> _buildWeeklyBarGroups(UsageTrackerService tracker, double maxVal) {
    int currentDayOfWeek = DateTime.now().weekday; // 1=Mon, 7=Sun
    int chartIndex = currentDayOfWeek == 7 ? 0 : currentDayOfWeek; 

    return List.generate(7, (index) {
      final isCurrent = index == chartIndex;
      final isSelected = tracker.selectedHistoricalDayIndex == index;
      final isFuture = index > chartIndex;
      
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: isFuture ? 0 : tracker.weeklyTotals[index],
            color: isSelected ? _purpleAccent : (isCurrent ? _cyanAccent : Colors.white24),
            width: 14,
            borderRadius: BorderRadius.circular(4),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: maxVal,
              color: Colors.white.withOpacity(0.02),
            )
          ),
        ],
      );
    });
  }

  Widget _buildWeeklyAppRow(AppUsageInfo app) {
    int h = app.usageMinutes ~/ 60;
    int m = app.usageMinutes % 60;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: _cyanAccent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(app.appName, style: const TextStyle(color: Colors.white, fontSize: 15))),
          Text('$h h $m m', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // =========================================================================
  // MONTHLY TAB
  // =========================================================================
  Widget _buildMonthlyTab(BuildContext context, UsageTrackerService tracker) {
    final now = DateTime.now();
    final monthName = DateFormat('MMMM yyyy').format(now);
    
    // Basic calendar logic
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final firstWeekday = firstDayOfMonth.weekday; // 1=Mon, 7=Sun
    final shift = firstWeekday == 7 ? 0 : firstWeekday; 

    String topApp = tracker.topApps.isNotEmpty ? tracker.topApps.first.appName : 'None';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(monthName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                    .map((d) => Text(d, style: TextStyle(color: _redAccent, fontWeight: FontWeight.bold)))
                    .toList(),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                ),
                itemCount: 42, // 6 rows max
                itemBuilder: (context, index) {
                  int dayNumber = index - shift + 1;
                  bool isValidDay = dayNumber > 0 && dayNumber <= daysInMonth;
                  
                  if (!isValidDay) return const SizedBox.shrink();

                  bool isToday = dayNumber == now.day;
                  bool isPast = dayNumber < now.day;
                  
                  // Mock progress logic for UI
                  double progress = 0.0;
                  if (isPast) progress = (0.4 + (dayNumber % 4) * 0.15).clamp(0.0, 1.0);
                  if (isToday) progress = (tracker.totalUsageMinutes / tracker.dailyGoalMinutes).clamp(0.0, 1.0);

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      if (isPast || isToday)
                        Transform.rotate(
                          angle: -3.14 / 2, // start from top
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 3,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isToday ? _redAccent : _purpleAccent.withOpacity(0.7),
                            ),
                          ),
                        ),
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          fontSize: 12,
                          color: isToday || isPast ? Colors.white : Colors.white24,
                          fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 32),
        const Text('Monthly Insights', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Most Used App', style: TextStyle(color: Colors.white, fontSize: 16)),
              Text(topApp, style: TextStyle(color: _purpleAccent, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        )
      ],
    );
  }
}
