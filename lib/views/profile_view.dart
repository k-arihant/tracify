import 'package:flutter/material.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1C29),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 32),
            _buildAddictionScoreCard(72),
            const SizedBox(height: 32),
            Align(
              alignment: Alignment.centerLeft,
              child: const Text('Achievements', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            _buildBadgeGallery(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: const Color(0xFF7E57C2).withOpacity(0.2),
          child: const Icon(Icons.person_outline_rounded, size: 50, color: Color(0xFF7E57C2)),
        ),
        const SizedBox(height: 16),
        const Text('Arihant Kurlikar', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        const Text('Silver Member', style: TextStyle(color: Color(0xFF7E57C2), fontSize: 14)),
      ],
    );
  }

  Widget _buildAddictionScoreCard(int score) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF222539),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Digital Addiction Score', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Based on 30-day trend', style: TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFD32F2F).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('HIGH', style: TextStyle(color: Color(0xFFD32F2F), fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 120,
                width: 120,
                child: CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 12,
                  backgroundColor: Colors.white.withOpacity(0.05),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF7E57C2)),
                ),
              ),
              Column(
                children: [
                  Text('$score', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  const Text('/100', style: TextStyle(color: Colors.white38, fontSize: 14)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Your usage has decreased by 12% this week!',
            style: TextStyle(color: Colors.greenAccent, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeGallery() {
    final badges = [
      {'icon': Icons.timer_outlined, 'label': 'Early Bird'},
      {'icon': Icons.nightlight_outlined, 'label': 'Night Owl'},
      {'icon': Icons.bolt_outlined, 'label': 'Focus Master'},
      {'icon': Icons.shield_outlined, 'label': 'App Guard'},
      {'icon': Icons.stars_outlined, 'label': '7-Day Streak'},
      {'icon': Icons.favorite_outline, 'label': 'Wellness'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: badges.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF222539),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(badges[index]['icon'] as IconData, color: const Color(0xFF7E57C2), size: 32),
              const SizedBox(height: 8),
              Text(
                badges[index]['label'] as String,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }
}
