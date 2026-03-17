import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ai_audit_record.dart';
import '../../models/ai_triage_result.dart';
import '../../models/incident.dart';
import '../../providers/app_settings_provider.dart';
import 'incident_timeline_screen.dart';
import '../../services/incident_service.dart';
import '../../utils/app_text.dart';

class IncidentListScreen extends StatefulWidget {
  const IncidentListScreen({super.key});

  @override
  State<IncidentListScreen> createState() => _IncidentListScreenState();
}

class _IncidentListScreenState extends State<IncidentListScreen> {
  final IncidentService _incidentService = IncidentService();
  late Future<_IncidentScreenData> _screenDataFuture;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _screenDataFuture = _loadData();
    _pollTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) {
        _refreshData(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<_IncidentScreenData> _loadData() async {
    final incidentsFuture = _incidentService.fetchIncidents();
    final auditsFuture = _incidentService.fetchAuditHistory();

    final incidents = await incidentsFuture;
    List<AiAuditRecord> audits = const <AiAuditRecord>[];
    try {
      audits = await auditsFuture;
    } catch (_) {
      // Keep incident history usable even if AI audit endpoint is unavailable.
      audits = const <AiAuditRecord>[];
    }

    return _IncidentScreenData(
      incidents: incidents,
      audits: audits,
    );
  }

  Future<void> _refreshData({bool silent = false}) async {
    if (!mounted) {
      return;
    }

    setState(() {
      _screenDataFuture = _loadData();
    });

    if (!silent) {
      await _screenDataFuture;
    }
  }

  Future<void> _runTriage(Incident incident) async {
    if (incident.id == null) {
      return;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final hasAiFullAccess = await _incidentService.hasAiFullAccess();
      final result = await _incidentService.triageIncident(
        incident.id!,
        dryRun: !hasAiFullAccess,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      await _refreshData(silent: true);
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (context) => _TriageResultDialog(result: result),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('${AppText.text(context, 'ai_triage_failed')}: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hideSensitive =
        context.watch<AppSettingsProvider>().hideSensitiveContent;

    return Scaffold(
      appBar:
          AppBar(title: Text(AppText.text(context, 'incident_history_title'))),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: FutureBuilder<_IncidentScreenData>(
          future: _screenDataFuture,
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
                          '${AppText.text(context, 'failed_load_incidents')}: ${snapshot.error}')),
                ],
              );
            }

            final screenData = snapshot.data ??
                const _IncidentScreenData(
                    incidents: <Incident>[], audits: <AiAuditRecord>[]);
            final incidents = screenData.incidents;
            final audits = screenData.audits;

            if (incidents.isEmpty) {
              return ListView(
                children: [
                  SizedBox(height: 120),
                  Center(child: Text(AppText.text(context, 'no_incidents'))),
                ],
              );
            }

            final latestAuditByIncident = <int, AiAuditRecord>{};
            for (final audit in audits) {
              final incidentId = audit.incidentId;
              if (incidentId != null &&
                  !latestAuditByIncident.containsKey(incidentId)) {
                latestAuditByIncident[incidentId] = audit;
              }
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...incidents.map((incident) {
                  final latestAudit = incident.id != null
                      ? latestAuditByIncident[incident.id]
                      : null;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hideSensitive ? '••••••••' : incident.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(hideSensitive
                                ? '••••••••'
                                : incident.description),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Chip(
                                    label: Text(
                                        '${AppText.text(context, 'status')}: ${incident.status}')),
                                Chip(
                                    label: Text(
                                        '${AppText.text(context, 'severity')}: ${incident.severity}')),
                                if (latestAudit?.urgency != null)
                                  Chip(
                                      label: Text(
                                          '${AppText.text(context, 'ai_urgency')}: ${latestAudit!.urgency}')),
                                if (latestAudit?.riskScore != null)
                                  Chip(
                                      label: Text(
                                          '${AppText.text(context, 'ai_risk')}: ${latestAudit!.riskScore}')),
                                if (latestAudit != null)
                                  Chip(
                                      label: Text(
                                          '${AppText.text(context, 'audit')} #${latestAudit.id}')),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  FilledButton.tonalIcon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              IncidentTimelineScreen(
                                                  incident: incident),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.timeline_outlined),
                                    label: Text(
                                        AppText.text(context, 'case_timeline')),
                                  ),
                                  FilledButton.tonalIcon(
                                    onPressed: () => _runTriage(incident),
                                    icon: const Icon(Icons.psychology_outlined),
                                    label: Text(
                                        AppText.text(context, 'run_ai_triage')),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                Text(AppText.text(context, 'triage_history'),
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (audits.isEmpty)
                  Text(AppText.text(context, 'no_ai_audits'))
                else
                  ...audits.take(8).map(
                        (audit) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title:
                              Text('${audit.endpointName} • ${audit.provider}'),
                          subtitle: Text(
                            '${AppText.text(context, 'urgency')}: ${audit.urgency ?? AppText.text(context, 'not_available')} • ${AppText.text(context, 'risk_score')}: ${audit.riskScore?.toString() ?? AppText.text(context, 'not_available')} • #${audit.id}',
                          ),
                          trailing: Icon(
                            audit.success
                                ? Icons.check_circle_outline
                                : Icons.error_outline,
                            color: audit.success ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/create-incident');
          if (mounted) {
            await _refreshData();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _IncidentScreenData {
  const _IncidentScreenData({required this.incidents, required this.audits});

  final List<Incident> incidents;
  final List<AiAuditRecord> audits;
}

class _TriageResultDialog extends StatelessWidget {
  const _TriageResultDialog({required this.result});

  final AiTriageResult result;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppText.text(context, 'ai_triage_result')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${AppText.text(context, 'urgency')}: ${result.urgency}'),
          if (result.riskScore != null)
            Text('${AppText.text(context, 'risk_score')}: ${result.riskScore}'),
          Text(
              '${AppText.text(context, 'audit_id')}: ${result.auditId ?? AppText.text(context, 'not_available')}'),
          const SizedBox(height: 12),
          Text('${AppText.text(context, 'recommended_actions')}:'),
          const SizedBox(height: 8),
          ...result.recommendedActions.map(
            (action) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('• $action'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppText.text(context, 'close')),
        ),
      ],
    );
  }
}
