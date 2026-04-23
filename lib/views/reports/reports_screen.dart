import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          _buildTabs(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMonthlyHeader(),
                  const SizedBox(height: 20),
                  _buildCalendar(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTabItem('Daily', false),
          _buildTabItem('Weekly', false),
          _buildTabItem('Monthly', true),
        ],
      ),
    );
  }

  Widget _buildTabItem(String label, bool isActive) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: isActive ? Colors.white : Colors.white54, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
        if (isActive) ...[
          const SizedBox(height: 4),
          Container(height: 3, width: 30, decoration: BoxDecoration(color: const Color(0xFF7E57C2), borderRadius: BorderRadius.circular(2))),
        ],
      ],
    );
  }

  Widget _buildMonthlyHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('April 2026', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Row(
          children: [
            Icon(Icons.chevron_left, color: Colors.white54),
            SizedBox(width: 20),
            Icon(Icons.chevron_right, color: Colors.white54),
          ],
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
      ),
      itemCount: 30,
      itemBuilder: (context, index) {
        return _buildCalendarDay(index + 1, (index + 1) % 5 == 0 ? 1.0 : (index + 1) % 3 == 0 ? 0.6 : 0.3);
      },
    );
  }

  Widget _buildCalendarDay(int day, double progress) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF222539),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: 40,
            width: 40,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 3,
              backgroundColor: Colors.white.withOpacity(0.05),
              valueColor: AlwaysStoppedAnimation<Color>(progress >= 1.0 ? Colors.red : const Color(0xFF7E57C2)),
            ),
          ),
          Text('$day', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
