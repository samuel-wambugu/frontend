import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/safe_checkin.dart';
import '../../providers/location_provider.dart';
import '../../services/alert_service.dart';
import '../../utils/app_text.dart';

class SafeCheckInsScreen extends StatefulWidget {
  const SafeCheckInsScreen({super.key});

  @override
  State<SafeCheckInsScreen> createState() => _SafeCheckInsScreenState();
}

class _SafeCheckInsScreenState extends State<SafeCheckInsScreen> {
  final AlertService _alertService = AlertService();
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  final _destinationController = TextEditingController();

  List<SafeCheckIn> _checkins = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  int _minutesFromNow = 30;
  int _graceMinutes = 10;

  @override
  void initState() {
    super.initState();
    _loadCheckIns();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _loadCheckIns() async {
    try {
      final checkins = await _alertService.getSafeCheckIns();
      if (!mounted) {
        return;
      }
      setState(() {
        _checkins = checkins;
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

  Future<void> _createCheckIn() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) {
      return;
    }

    final locationProvider = context.read<LocationProvider>();
    await locationProvider.getCurrentLocation();

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _alertService.createSafeCheckIn(
        title: _titleController.text.trim(),
        note: _noteController.text.trim(),
        destination: _destinationController.text.trim(),
        scheduledFor: DateTime.now().add(Duration(minutes: _minutesFromNow)),
        graceMinutes: _graceMinutes,
        locationSnapshot: locationProvider.getLocationJson(),
      );

      _titleController.clear();
      _noteController.clear();
      _destinationController.clear();
      await _loadCheckIns();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'checkin_created'))),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'checkin_failed'))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _completeCheckIn(SafeCheckIn checkin) async {
    try {
      await _alertService.completeSafeCheckIn(checkin.id);
      await _loadCheckIns();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'checkin_completed'))),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'checkin_failed'))),
      );
    }
  }

  Future<void> _cancelCheckIn(SafeCheckIn checkin) async {
    try {
      await _alertService.cancelSafeCheckIn(checkin.id);
      await _loadCheckIns();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'checkin_cancelled'))),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'checkin_failed'))),
      );
    }
  }

  String _statusLabel(BuildContext context, String status) {
    switch (status) {
      case 'completed':
        return AppText.text(context, 'completed');
      case 'missed':
        return AppText.text(context, 'missed');
      case 'cancelled':
        return AppText.text(context, 'cancel');
      case 'scheduled':
      default:
        return AppText.text(context, 'scheduled');
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('MMM d, HH:mm');

    return Scaffold(
      appBar: AppBar(title: Text(AppText.text(context, 'safe_checkins'))),
      body: RefreshIndicator(
        onRefresh: _loadCheckIns,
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
                        AppText.text(context, 'schedule_checkin'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: AppText.text(context, 'checkin_title'),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppText.text(
                              context,
                              'validation_checkin_title_required',
                            );
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _destinationController,
                        decoration: InputDecoration(
                          labelText: AppText.text(context, 'checkin_destination'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _noteController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: AppText.text(context, 'checkin_note'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: _minutesFromNow,
                        decoration: InputDecoration(
                          labelText:
                              AppText.text(context, 'checkin_schedule_minutes'),
                          border: const OutlineInputBorder(),
                        ),
                        items: const [15, 30, 45, 60, 90].map((minutes) {
                          return DropdownMenuItem(
                            value: minutes,
                            child: Text('$minutes min'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _minutesFromNow = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: _graceMinutes,
                        decoration: InputDecoration(
                          labelText:
                              AppText.text(context, 'checkin_grace_minutes'),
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
                              _graceMinutes = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _isSubmitting ? null : _createCheckIn,
                        child: Text(AppText.text(context, 'schedule_checkin')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_checkins.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Center(child: Text(AppText.text(context, 'no_checkins'))),
              )
            else
              ..._checkins.map((checkin) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            checkin.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          if (checkin.destination.isNotEmpty)
                            Text(checkin.destination),
                          if (checkin.note.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(checkin.note),
                          ],
                          const SizedBox(height: 10),
                          Text('${formatter.format(checkin.scheduledFor.toLocal())} • ${_statusLabel(context, checkin.status)}'),
                          const SizedBox(height: 10),
                          if (checkin.isScheduled)
                            Wrap(
                              spacing: 8,
                              children: [
                                FilledButton.tonal(
                                  onPressed: () => _completeCheckIn(checkin),
                                  child: Text(AppText.text(context, 'complete_checkin')),
                                ),
                                OutlinedButton(
                                  onPressed: () => _cancelCheckIn(checkin),
                                  child: Text(AppText.text(context, 'cancel_checkin')),
                                ),
                              ],
                            )
                          else if (checkin.escalatedAlertId != null)
                            Text('Alert #${checkin.escalatedAlertId}'),
                        ],
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
