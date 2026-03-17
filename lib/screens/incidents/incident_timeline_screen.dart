import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/incident.dart';
import '../../models/incident_journal_entry.dart';
import '../../models/incident_timeline_event.dart';
import '../../providers/app_settings_provider.dart';
import '../../services/incident_service.dart';
import '../../utils/app_text.dart';

class IncidentTimelineScreen extends StatefulWidget {
  const IncidentTimelineScreen({super.key, required this.incident});

  final Incident incident;

  @override
  State<IncidentTimelineScreen> createState() => _IncidentTimelineScreenState();
}

class _IncidentTimelineScreenState extends State<IncidentTimelineScreen> {
  final IncidentService _incidentService = IncidentService();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  List<IncidentTimelineEvent> _events = [];
  List<IncidentJournalEntry> _journal = [];
  bool _loading = true;
  bool _saving = false;
  String _riskLevel = 'medium';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _noteController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        _incidentService.fetchIncidentTimeline(widget.incident.id!),
        _incidentService.fetchIncidentJournal(widget.incident.id!),
      ]);
      if (!mounted) {
        return;
      }
      setState(() {
        _events = results[0] as List<IncidentTimelineEvent>;
        _journal = results[1] as List<IncidentJournalEntry>;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _addJournalEntry() async {
    if (_noteController.text.trim().isEmpty || _saving) {
      return;
    }

    setState(() {
      _saving = true;
    });

    final tags = _tagsController.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    try {
      await _incidentService.addIncidentJournalEntry(
        widget.incident.id!,
        note: _noteController.text.trim(),
        riskLevel: _riskLevel,
        tags: tags,
      );

      _noteController.clear();
      _tagsController.clear();
      await _loadData();

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'journal_saved'))),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'journal_save_failed'))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Color _riskColor(String riskLevel) {
    switch (riskLevel) {
      case 'critical':
        return const Color(0xFFB91C1C);
      case 'high':
        return const Color(0xFFEA580C);
      case 'medium':
        return const Color(0xFFD97706);
      case 'low':
      default:
        return const Color(0xFF15803D);
    }
  }

  String _masked(String value, bool shouldMask) {
    if (!shouldMask) {
      return value;
    }
    return '••••••••';
  }

  @override
  Widget build(BuildContext context) {
    final hideSensitive =
        context.watch<AppSettingsProvider>().hideSensitiveContent;
    final formatter = DateFormat('MMM d, HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.text(context, 'case_timeline')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.incident.title,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text(_masked(
                              widget.incident.description, hideSensitive)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppText.text(context, 'risk_timeline'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_events.isEmpty)
                    Text(AppText.text(context, 'no_timeline_events'))
                  else
                    ..._events.map(
                      (event) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _riskColor(event.riskLevel),
                            radius: 7,
                          ),
                          title: Text(event.title),
                          subtitle: Text(
                            '${formatter.format(event.timestamp.toLocal())}\n${_masked(event.details, hideSensitive)}',
                          ),
                          isThreeLine: true,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    AppText.text(context, 'case_journal'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          TextField(
                            controller: _noteController,
                            maxLines: 4,
                            decoration: InputDecoration(
                              labelText: AppText.text(context, 'journal_note'),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _tagsController,
                            decoration: InputDecoration(
                              labelText: AppText.text(context, 'journal_tags'),
                              hintText: 'unsafe_route, witness',
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                            value: _riskLevel,
                            decoration: InputDecoration(
                              labelText: AppText.text(context, 'risk_level'),
                              border: const OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'low', child: Text('Low')),
                              DropdownMenuItem(
                                  value: 'medium', child: Text('Medium')),
                              DropdownMenuItem(
                                  value: 'high', child: Text('High')),
                              DropdownMenuItem(
                                  value: 'critical', child: Text('Critical')),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _riskLevel = value;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _saving ? null : _addJournalEntry,
                            child: Text(
                                AppText.text(context, 'save_journal_entry')),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_journal.isEmpty)
                    Text(AppText.text(context, 'no_journal_entries'))
                  else
                    ..._journal.map(
                      (entry) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(_masked(entry.note, hideSensitive)),
                          subtitle: Text(
                            '${entry.authorUsername} • ${formatter.format(entry.createdAt.toLocal())}',
                          ),
                          trailing: Chip(label: Text(entry.riskLevel)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
