import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/alert_service.dart';

class EmergencyAlertDeliveryScreen extends StatefulWidget {
  const EmergencyAlertDeliveryScreen({super.key, required this.alertId});

  final int alertId;

  @override
  State<EmergencyAlertDeliveryScreen> createState() =>
      _EmergencyAlertDeliveryScreenState();
}

class _EmergencyAlertDeliveryScreenState
    extends State<EmergencyAlertDeliveryScreen> {
  final AlertService _alertService = AlertService();

  Map<String, dynamic>? _statusPayload;
  bool _isLoading = true;
  bool _isRetrying = false;
  String? _errorMessage;
  Timer? _pollTimer;
  String _activeFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadStatus();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        _loadStatus(silent: true);
      }
    });
  }

  Future<void> _retryFailedChannels() async {
    if (_isRetrying) {
      return;
    }

    setState(() {
      _isRetrying = true;
    });

    try {
      final result = await _alertService.retryFailedChannels(widget.alertId);
      if (!mounted) {
        return;
      }

      final retried = (result['retried'] ?? 0) as int;
      final succeeded = (result['succeeded'] ?? 0) as int;
      final failed = (result['failed'] ?? 0) as int;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            retried == 0
                ? 'No failed channels to retry.'
                : 'Retry complete: $succeeded succeeded, $failed failed.',
          ),
        ),
      );

      await _loadStatus(silent: true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Retry failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRetrying = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadStatus({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final payload =
          await _alertService.getAlertDeliveryStatus(widget.alertId);
      if (!mounted) {
        return;
      }
      setState(() {
        _statusPayload = payload;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final channels =
        (_statusPayload?['channels'] as Map<String, dynamic>?) ?? {};
    final hasFailures = channels.values.any((item) {
      final value = item as Map<String, dynamic>;
      return ((value['failed'] ?? 0) as int) > 0;
    });
    final filteredEntries = channels.entries.where((entry) {
      final value = entry.value as Map<String, dynamic>;
      final failed = (value['failed'] ?? 0) as int;

      if (_activeFilter == 'failed') {
        return failed > 0;
      }
      if (_activeFilter == 'voice') {
        return entry.key.toLowerCase() == 'voicecall';
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alert Delivery Status'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadStatus,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(_errorMessage!),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadStatus,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: ListTile(
                          title: Text('Alert #${widget.alertId}'),
                          subtitle: Text(
                            'Status: ${_statusPayload?['alert_status'] ?? 'unknown'}\n'
                            'Type: ${_statusPayload?['alert_type'] ?? 'unknown'}',
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _activeFilter == 'all',
                            onSelected: (_) {
                              setState(() {
                                _activeFilter = 'all';
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Failed'),
                            selected: _activeFilter == 'failed',
                            onSelected: (_) {
                              setState(() {
                                _activeFilter = 'failed';
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('VoiceCall'),
                            selected: _activeFilter == 'voice',
                            onSelected: (_) {
                              setState(() {
                                _activeFilter = 'voice';
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (channels.isEmpty)
                        const Card(
                          child: ListTile(
                            title: Text('No delivery logs yet'),
                            subtitle: Text(
                              'Dispatch is still in progress. Pull to refresh.',
                            ),
                          ),
                        )
                      else if (filteredEntries.isEmpty)
                        const Card(
                          child: ListTile(
                            title: Text('No channels match this filter'),
                            subtitle: Text('Try another filter or refresh.'),
                          ),
                        )
                      else
                        ...filteredEntries.map((entry) {
                          final value = entry.value as Map<String, dynamic>;
                          final sent = (value['sent'] ?? 0) as int;
                          final failed = (value['failed'] ?? 0) as int;
                          final lastStatus =
                              (value['last_status'] ?? '').toString();
                          final lastResponse =
                              (value['last_response'] ?? '').toString();
                          final channelStyle = _channelStyle(entry.key);

                          return Card(
                            color: channelStyle.backgroundColor,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(channelStyle.icon,
                                          color: channelStyle.iconColor),
                                      const SizedBox(width: 8),
                                      Text(
                                        entry.key,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      Chip(
                                        avatar:
                                            const Icon(Icons.check, size: 16),
                                        label: Text('Sent: $sent'),
                                      ),
                                      Chip(
                                        avatar: const Icon(Icons.error_outline,
                                            size: 16),
                                        label: Text('Failed: $failed'),
                                      ),
                                      Chip(label: Text('Last: $lastStatus')),
                                    ],
                                  ),
                                  if (lastResponse.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      lastResponse,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
      floatingActionButton: hasFailures
          ? FloatingActionButton.extended(
              onPressed: _isRetrying ? null : _retryFailedChannels,
              icon: _isRetrying
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.replay_circle_filled),
              label: Text(_isRetrying ? 'Retrying...' : 'Retry Failed'),
            )
          : null,
    );
  }

  _ChannelStyle _channelStyle(String channelName) {
    final normalized = channelName.toLowerCase();
    if (normalized == 'voicecall') {
      return const _ChannelStyle(
        icon: Icons.call,
        iconColor: Color(0xFFDC2626),
        backgroundColor: Color(0xFFFFF1F2),
      );
    }
    if (normalized.contains('sms')) {
      return const _ChannelStyle(
        icon: Icons.sms,
        iconColor: Color(0xFF0369A1),
        backgroundColor: Color(0xFFF0F9FF),
      );
    }
    if (normalized.contains('push')) {
      return const _ChannelStyle(
        icon: Icons.notifications_active,
        iconColor: Color(0xFF7C3AED),
        backgroundColor: Color(0xFFF5F3FF),
      );
    }
    if (normalized.contains('email')) {
      return const _ChannelStyle(
        icon: Icons.mail,
        iconColor: Color(0xFF166534),
        backgroundColor: Color(0xFFF0FDF4),
      );
    }

    return const _ChannelStyle(
      icon: Icons.info_outline,
      iconColor: Color(0xFF334155),
      backgroundColor: Color(0xFFF8FAFC),
    );
  }
}

class _ChannelStyle {
  const _ChannelStyle({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
  });

  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
}
