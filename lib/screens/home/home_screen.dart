import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/sensor_provider.dart';
import '../../utils/app_text.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<LocationProvider>().getCurrentLocation();
      context.read<SensorProvider>().startMonitoring();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.text(context, 'safety_dashboard')),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderBanner(),
            const SizedBox(height: 18),
            _buildEmergencyButton(context),
            const SizedBox(height: 18),
            Text(
              AppText.text(context, 'quick_actions'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildQuickActions(context),
            const SizedBox(height: 20),
            Text(
              AppText.text(context, 'safety_status'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSafetyStatus(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F4C81), Color(0xFF12738A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppText.text(context, 'home_banner_title'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppText.text(context, 'home_banner_subtitle'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyButton(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.red, Colors.redAccent],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.3),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.pushNamed(context, '/emergency'),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 80, color: Colors.white),
              const SizedBox(height: 16),
              Text(
                AppText.text(context, 'emergency_button_title'),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppText.text(context, 'emergency_button_subtitle'),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildActionCard(
          icon: Icons.mic,
          title: AppText.text(context, 'voice_recording'),
          color: Colors.purple,
          onTap: () => Navigator.pushNamed(context, '/voice-recording'),
        ),
        _buildActionCard(
          icon: Icons.report,
          title: AppText.text(context, 'report_incident'),
          color: Colors.orange,
          onTap: () => Navigator.pushNamed(context, '/create-incident'),
        ),
        _buildActionCard(
          icon: Icons.contacts,
          title: AppText.text(context, 'emergency_contacts'),
          color: Colors.blue,
          onTap: () => Navigator.pushNamed(context, '/emergency-contacts'),
        ),
        _buildActionCard(
          icon: Icons.schedule_send,
          title: AppText.text(context, 'safe_checkin'),
          color: const Color(0xFF7C3AED),
          onTap: () => Navigator.pushNamed(context, '/safe-checkins'),
        ),
        _buildActionCard(
          icon: Icons.radar,
          title: AppText.text(context, 'live_safety_session'),
          color: const Color(0xFFEF4444),
          onTap: () => Navigator.pushNamed(context, '/live-sessions'),
        ),
        _buildActionCard(
          icon: Icons.history,
          title: AppText.text(context, 'incident_history'),
          color: Colors.green,
          onTap: () => Navigator.pushNamed(context, '/incidents'),
        ),
        _buildActionCard(
          icon: Icons.support_agent,
          title: AppText.text(context, 'safety_assistant'),
          color: const Color(0xFF0EA5A4),
          onTap: () => Navigator.pushNamed(context, '/safety-assistant'),
        ),
        _buildActionCard(
          icon: Icons.map_outlined,
          title: AppText.text(context, 'authorities_action'),
          color: const Color(0xFF2563EB),
          onTap: () => Navigator.pushNamed(context, '/authorities-list'),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyStatus() {
    return Consumer2<LocationProvider, SensorProvider>(
      builder: (context, locationProvider, sensorProvider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildStatusRow(
                  icon: Icons.location_on,
                  title: AppText.text(context, 'location_tracking'),
                  isActive: locationProvider.currentPosition != null,
                ),
                const Divider(),
                _buildStatusRow(
                  icon: Icons.sensors,
                  title: AppText.text(context, 'sensor_monitoring'),
                  isActive: sensorProvider.isMonitoring,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusRow({
    required IconData icon,
    required String title,
    required bool isActive,
  }) {
    return Row(
      children: [
        Icon(icon, color: isActive ? Colors.green : Colors.grey),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isActive
                ? Colors.green.withValues(alpha: 0.1)
                : Colors.grey.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            isActive
                ? AppText.text(context, 'active')
                : AppText.text(context, 'inactive'),
            style: TextStyle(
              color: isActive ? Colors.green : Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
