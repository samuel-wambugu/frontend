import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/ai_owner_inbox_thread.dart';
import '../../services/incident_service.dart';
import '../../services/push_notification_service.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_text.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static final IncidentService _incidentService = IncidentService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppText.text(context, 'profile'))),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.user;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const CircleAvatar(
                radius: 50,
                child: Icon(Icons.person, size: 50),
              ),
              const SizedBox(height: 16),
              Text(
                user?.username ?? AppText.text(context, 'guest'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                user?.email ?? '',
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.settings),
                title: Text(AppText.text(context, 'settings')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, '/settings'),
              ),
              ListTile(
                leading: const Icon(Icons.groups_outlined),
                title: Text(AppText.text(context, 'trusted_circle_contacts')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.pushNamed(context, '/emergency-contacts'),
              ),
              ListTile(
                leading: const Icon(Icons.mark_chat_unread_outlined),
                title: Text(AppText.text(context, 'owner_inbox')),
                trailing: ValueListenableBuilder<int>(
                  valueListenable:
                      PushNotificationService.instance.inboxRefreshSignal,
                  builder: (context, _, __) =>
                      FutureBuilder<List<AiOwnerInboxThread>>(
                    future: _incidentService.fetchOwnerInboxThreads(),
                    builder: (context, snapshot) {
                      final threads =
                          snapshot.data ?? const <AiOwnerInboxThread>[];
                      final totalUnread = threads.fold<int>(
                        0,
                        (sum, thread) => sum + thread.unreadCount,
                      );

                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (totalUnread > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$totalUnread',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          const SizedBox(width: 6),
                          const Icon(Icons.chevron_right),
                        ],
                      );
                    },
                  ),
                ),
                onTap: () => Navigator.pushNamed(context, '/owner-inbox'),
              ),
              ListTile(
                leading: const Icon(Icons.history_toggle_off),
                title: const Text('Alert Delivery History'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.pushNamed(context, '/alert-delivery-history'),
              ),
              ListTile(
                leading: const Icon(Icons.help),
                title: Text(AppText.text(context, 'help_support')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.info),
                title: Text(AppText.text(context, 'about')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text(
                  AppText.text(context, 'logout'),
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  await authProvider.logout();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
