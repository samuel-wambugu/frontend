import 'package:flutter/material.dart';

import '../../models/ai_owner_inbox_thread.dart';
import '../../services/incident_service.dart';
import '../../utils/app_text.dart';
import 'owner_inbox_thread_screen.dart';

class OwnerInboxScreen extends StatefulWidget {
  const OwnerInboxScreen({super.key});

  @override
  State<OwnerInboxScreen> createState() => _OwnerInboxScreenState();
}

class _OwnerInboxScreenState extends State<OwnerInboxScreen> {
  final IncidentService _incidentService = IncidentService();
  late Future<List<AiOwnerInboxThread>> _threadsFuture;

  @override
  void initState() {
    super.initState();
    _threadsFuture = _incidentService.fetchOwnerInboxThreads();
  }

  Future<void> _refresh() async {
    setState(() {
      _threadsFuture = _incidentService.fetchOwnerInboxThreads();
    });
    await _threadsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.text(context, 'owner_inbox')),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<AiOwnerInboxThread>>(
          future: _threadsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: Text(
                      '${AppText.text(context, 'owner_inbox_load_failed')}: ${snapshot.error}',
                    ),
                  ),
                ],
              );
            }

            final threads = snapshot.data ?? const <AiOwnerInboxThread>[];
            final totalUnread = threads.fold<int>(
              0,
              (sum, thread) => sum + thread.unreadCount,
            );
            if (threads.isEmpty) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: Text(AppText.text(context, 'owner_inbox_empty')),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: threads.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: _UnreadBadge(count: totalUnread),
                  );
                }

                final thread = threads[index - 1];
                final counterpart = thread.assignedOwnerUsername.isNotEmpty
                    ? thread.assignedOwnerUsername
                    : thread.requesterUsername;

                return Card(
                  child: ListTile(
                    title: Text(thread.subject),
                    subtitle: Text(
                      '${thread.latestMessagePreview}\n${AppText.text(context, 'with_label')}: $counterpart',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          thread.status.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        _UnreadBadge(count: thread.unreadCount),
                      ],
                    ),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => OwnerInboxThreadScreen(
                            threadId: thread.id,
                          ),
                        ),
                      );
                      if (mounted) {
                        _refresh();
                      }
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final hasUnread = count > 0;
    final label = hasUnread
        ? '${AppText.text(context, 'unread')}: $count'
        : AppText.text(context, 'no_unread');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: hasUnread ? const Color(0xFFEF4444) : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: hasUnread ? Colors.white : const Color(0xFF0F172A),
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
