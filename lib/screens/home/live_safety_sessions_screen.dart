import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/emergency_contact.dart';
import '../../models/live_safety_session.dart';
import '../../providers/app_settings_provider.dart';
import '../../providers/location_provider.dart';
import '../../services/alert_service.dart';
import '../../utils/app_text.dart';

class LiveSafetySessionsScreen extends StatefulWidget {
  const LiveSafetySessionsScreen({super.key});

  @override
  State<LiveSafetySessionsScreen> createState() =>
      _LiveSafetySessionsScreenState();
}

class _LiveSafetySessionsScreenState extends State<LiveSafetySessionsScreen> {
  final AlertService _alertService = AlertService();
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  final _destinationController = TextEditingController();

  List<LiveSafetySession> _sessions = [];
  List<EmergencyContact> _contacts = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  int _durationMinutes = 60;
  int _intervalMinutes = 15;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _loadSessions() async {
    try {
      final results = await Future.wait([
        _alertService.getLiveSafetySessions(),
        _alertService.getEmergencyContacts(),
      ]);
      final sessions = results[0] as List<LiveSafetySession>;
      final contacts = results[1] as List<EmergencyContact>;
      if (!mounted) {
        return;
      }
      setState(() {
        _sessions = sessions;
        _contacts = contacts;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<int> _defaultTrustedContactIds() {
    return _contacts
        .where((item) => item.isActive && item.isTrustedCircle)
        .map((item) => item.id!)
        .toList();
  }

  Future<void> _toggleTrustedCircleContact(EmergencyContact contact) async {
    try {
      await _alertService.updateEmergencyContact(
        contact.id!,
        {'is_trusted_circle': !contact.isTrustedCircle},
      );
      await _loadSessions();
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(AppText.text(context, 'trusted_circle_update_failed'))),
      );
    }
  }

  Future<void> _openTrustedCircleManager() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppText.text(context, 'trusted_circle_contacts'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                if (_contacts.isEmpty)
                  Text(AppText.text(context, 'no_emergency_contacts_available'))
                else
                  ..._contacts.map(
                    (contact) => SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: contact.isTrustedCircle,
                      onChanged: (_) => _toggleTrustedCircleContact(contact),
                      title: Text(contact.name),
                      subtitle: Text(contact.phoneNumber),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _assignTrustedCircle(LiveSafetySession session) async {
    final initial = session.trustedContactIds.toSet();
    final selected = Set<int>.from(initial);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppText.text(context, 'assign_trusted_circle'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    if (_contacts.where((item) => item.isActive).isEmpty)
                      Text(AppText.text(
                          context, 'no_emergency_contacts_available'))
                    else
                      ..._contacts.where((item) => item.isActive).map(
                            (contact) => CheckboxListTile(
                              value: selected.contains(contact.id),
                              onChanged: (checked) {
                                setLocalState(() {
                                  if (checked == true) {
                                    selected.add(contact.id!);
                                  } else {
                                    selected.remove(contact.id);
                                  }
                                });
                              },
                              title: Text(contact.name),
                              subtitle: Text(contact.phoneNumber),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () async {
                        try {
                          await _alertService.setSessionTrustedCircle(
                            session.id,
                            selected.toList(),
                          );
                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                          await _loadSessions();
                        } catch (_) {
                          if (!context.mounted) {
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                AppText.text(
                                    context, 'trusted_circle_update_failed'),
                              ),
                            ),
                          );
                        }
                      },
                      child: Text(AppText.text(context, 'save')),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _notifyTrustedCircle(LiveSafetySession session) async {
    try {
      final result = await _alertService.notifySessionTrustedCircle(session.id);
      if (!mounted) {
        return;
      }
      final sent = result['sent'] ?? 0;
      final failed = result['failed'] ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Trusted-circle notified: $sent sent, $failed failed')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(AppText.text(context, 'trusted_circle_notify_failed'))),
      );
    }
  }

  Future<void> _startSession() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) {
      return;
    }

    final locationProvider = context.read<LocationProvider>();
    await locationProvider.getCurrentLocation();

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _alertService.createLiveSafetySession(
        title: _titleController.text.trim(),
        note: _noteController.text.trim(),
        destination: _destinationController.text.trim(),
        expiresAt: DateTime.now().add(Duration(minutes: _durationMinutes)),
        checkInIntervalMinutes: _intervalMinutes,
        currentLocation: locationProvider.getLocationJson(),
        trustedContactIds: _defaultTrustedContactIds(),
      );

      _titleController.clear();
      _noteController.clear();
      _destinationController.clear();
      await _loadSessions();

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'session_started'))),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'session_update_failed'))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _pingSession(LiveSafetySession session) async {
    try {
      final locationProvider = context.read<LocationProvider>();
      await locationProvider.getCurrentLocation();
      await _alertService.pingLiveSafetySession(
        session.id,
        location: locationProvider.getLocationJson(),
      );
      await _loadSessions();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'session_pinged'))),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'session_update_failed'))),
      );
    }
  }

  Future<void> _completeSession(LiveSafetySession session) async {
    try {
      await _alertService.completeLiveSafetySession(session.id);
      await _loadSessions();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'session_completed'))),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'session_update_failed'))),
      );
    }
  }

  Future<void> _cancelSession(LiveSafetySession session) async {
    try {
      await _alertService.cancelLiveSafetySession(session.id);
      await _loadSessions();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'session_cancelled'))),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'session_update_failed'))),
      );
    }
  }

  String _statusLabel(BuildContext context, String status) {
    switch (status) {
      case 'completed':
        return AppText.text(context, 'completed');
      case 'cancelled':
        return AppText.text(context, 'cancel');
      case 'escalated':
        return AppText.text(context, 'missed');
      case 'active':
      default:
        return AppText.text(context, 'active');
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('MMM d, HH:mm');
    final hideSensitive =
        context.watch<AppSettingsProvider>().hideSensitiveContent;

    return Scaffold(
      appBar:
          AppBar(title: Text(AppText.text(context, 'live_safety_sessions'))),
      body: RefreshIndicator(
        onRefresh: _loadSessions,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        AppText.text(context, 'start_live_session'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: AppText.text(context, 'session_title'),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppText.text(
                              context,
                              'validation_session_title_required',
                            );
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _destinationController,
                        decoration: InputDecoration(
                          labelText:
                              AppText.text(context, 'session_destination'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _noteController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: AppText.text(context, 'session_note'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: _durationMinutes,
                        decoration: InputDecoration(
                          labelText:
                              AppText.text(context, 'session_duration_minutes'),
                          border: const OutlineInputBorder(),
                        ),
                        items: const [30, 45, 60, 90, 120].map((minutes) {
                          return DropdownMenuItem(
                            value: minutes,
                            child: Text('$minutes min'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _durationMinutes = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: _intervalMinutes,
                        decoration: InputDecoration(
                          labelText:
                              AppText.text(context, 'session_interval_minutes'),
                          border: const OutlineInputBorder(),
                        ),
                        items: const [5, 10, 15, 20, 30].map((minutes) {
                          return DropdownMenuItem(
                            value: minutes,
                            child: Text('$minutes min'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _intervalMinutes = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _isSubmitting ? null : _startSession,
                        child:
                            Text(AppText.text(context, 'start_live_session')),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _openTrustedCircleManager,
                        icon: const Icon(Icons.groups_outlined),
                        label: Text(
                            AppText.text(context, 'manage_trusted_circle')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_sessions.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Center(
                  child: Text(AppText.text(context, 'no_live_sessions')),
                ),
              )
            else
              ..._sessions.map(
                (session) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        if (session.destination.isNotEmpty)
                          Text(
                              hideSensitive ? '••••••••' : session.destination),
                        if (session.note.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(hideSensitive ? '••••••••' : session.note),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          '${AppText.text(context, 'expires')}: ${formatter.format(session.expiresAt.toLocal())}',
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${AppText.text(context, 'status')}: ${_statusLabel(context, session.status)}',
                        ),
                        if (session.escalatedAlertId != null) ...[
                          const SizedBox(height: 4),
                          Text('Alert #${session.escalatedAlertId}'),
                        ],
                        const SizedBox(height: 10),
                        if (session.isActive)
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.tonal(
                                onPressed: () => _pingSession(session),
                                child: Text(AppText.text(context, 'ping_now')),
                              ),
                              FilledButton.tonal(
                                onPressed: () => _completeSession(session),
                                child: Text(
                                  AppText.text(context, 'complete_session'),
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () => _cancelSession(session),
                                child: Text(
                                    AppText.text(context, 'cancel_session')),
                              ),
                              OutlinedButton(
                                onPressed: () => _assignTrustedCircle(session),
                                child: Text(AppText.text(
                                    context, 'assign_trusted_circle')),
                              ),
                              OutlinedButton(
                                onPressed: session.trustedContactIds.isEmpty
                                    ? null
                                    : () => _notifyTrustedCircle(session),
                                child: Text(AppText.text(
                                    context, 'notify_trusted_circle')),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
