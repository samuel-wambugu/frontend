import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ai_owner_inbox_thread.dart';
import '../../providers/auth_provider.dart';
import '../../services/incident_service.dart';
import '../../utils/app_text.dart';

class OwnerInboxThreadScreen extends StatefulWidget {
  const OwnerInboxThreadScreen({required this.threadId, super.key});

  final int threadId;

  @override
  State<OwnerInboxThreadScreen> createState() => _OwnerInboxThreadScreenState();
}

class _OwnerInboxThreadScreenState extends State<OwnerInboxThreadScreen> {
  final IncidentService _incidentService = IncidentService();
  final TextEditingController _replyController = TextEditingController();
  late Future<AiOwnerInboxThread> _threadFuture;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _threadFuture =
        _incidentService.fetchOwnerInboxThreadDetail(widget.threadId);
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() {
      _threadFuture =
          _incidentService.fetchOwnerInboxThreadDetail(widget.threadId);
    });
    await _threadFuture;
  }

  Future<void> _sendReply() async {
    final body = _replyController.text.trim();
    if (body.isEmpty || _isSending) {
      return;
    }

    try {
      final latestThread =
          await _incidentService.fetchOwnerInboxThreadDetail(widget.threadId);
      if (latestThread.status == 'closed') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text(AppText.text(context, 'thread_closed_reply_blocked'))),
          );
        }
        return;
      }
    } catch (_) {
      // Continue and let send endpoint return a concrete error if thread load fails.
    }

    setState(() {
      _isSending = true;
    });

    try {
      await _incidentService.sendOwnerInboxMessage(widget.threadId, body: body);
      _replyController.clear();
      await _reload();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppText.text(context, 'owner_inbox_reply_failed')}: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Future<void> _updateThread({
    String? status,
    int? assignedOwnerUserId,
    bool includeAssignedOwner = false,
  }) async {
    try {
      await _incidentService.updateOwnerInboxThread(
        widget.threadId,
        status: status,
        assignedOwnerUserId: assignedOwnerUserId,
        includeAssignedOwner: includeAssignedOwner,
      );
      await _reload();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppText.text(context, 'owner_inbox_manage_failed')}: $error',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final canManage = authProvider.user?.isOwner == true ||
        authProvider.user?.isStaff == true;

    return Scaffold(
      appBar: AppBar(title: Text(AppText.text(context, 'owner_inbox_thread'))),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _reload,
              child: FutureBuilder<AiOwnerInboxThread>(
                future: _threadFuture,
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

                  final thread = snapshot.data!;
                  final isClosed = thread.status == 'closed';
                  return ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                thread.subject,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${AppText.text(context, 'requested_by')}: ${thread.requesterUsername}',
                              ),
                              if (thread.assignedOwnerUsername.isNotEmpty)
                                Text(
                                  '${AppText.text(context, 'assigned_owner')}: ${thread.assignedOwnerUsername}',
                                ),
                              const SizedBox(height: 8),
                              Text(
                                '${AppText.text(context, 'status')}: ${thread.status.toUpperCase()}',
                              ),
                              if (canManage) ...[
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (isClosed)
                                      FilledButton.tonal(
                                        onPressed: () =>
                                            _updateThread(status: 'open'),
                                        child: Text(AppText.text(
                                            context, 'reopen_thread')),
                                      )
                                    else
                                      FilledButton.tonal(
                                        onPressed: () =>
                                            _updateThread(status: 'closed'),
                                        child: Text(AppText.text(
                                            context, 'close_thread')),
                                      ),
                                    PopupMenuButton<int?>(
                                      onSelected: (ownerId) {
                                        _updateThread(
                                          assignedOwnerUserId: ownerId,
                                          includeAssignedOwner: true,
                                        );
                                      },
                                      itemBuilder: (context) {
                                        final items = <PopupMenuEntry<int?>>[
                                          PopupMenuItem<int?>(
                                            value: null,
                                            child: Text(AppText.text(
                                                context, 'unassign_owner')),
                                          ),
                                        ];
                                        for (final owner
                                            in thread.availableOwnerOptions) {
                                          items.add(
                                            PopupMenuItem<int?>(
                                              value: owner.id,
                                              child: Text(owner.username),
                                            ),
                                          );
                                        }
                                        return items;
                                      },
                                      child: Chip(
                                        avatar: const Icon(Icons.swap_horiz,
                                            size: 18),
                                        label: Text(AppText.text(
                                            context, 'reassign_thread')),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...thread.messages.map((message) {
                        final ownerReply = message.isOwnerReply;
                        return Align(
                          alignment: ownerReply
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            constraints: const BoxConstraints(maxWidth: 320),
                            decoration: BoxDecoration(
                              color: ownerReply
                                  ? const Color(0xFFE2E8F0)
                                  : Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  message.senderUsername.isEmpty
                                      ? message.senderRole
                                      : message.senderUsername,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: ownerReply
                                        ? const Color(0xFF0F172A)
                                        : Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  message.body,
                                  style: TextStyle(
                                    color: ownerReply
                                        ? const Color(0xFF0F172A)
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText:
                            AppText.text(context, 'owner_inbox_reply_hint'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _isSending ? null : _sendReply,
                    child: _isSending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
