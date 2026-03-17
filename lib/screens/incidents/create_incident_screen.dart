import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/incident.dart';
import '../../providers/location_provider.dart';
import '../../services/incident_service.dart';
import '../../utils/app_text.dart';

class CreateIncidentScreen extends StatefulWidget {
  const CreateIncidentScreen({super.key});

  @override
  State<CreateIncidentScreen> createState() => _CreateIncidentScreenState();
}

class _CreateIncidentScreenState extends State<CreateIncidentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationDescriptionController = TextEditingController();
  final IncidentService _incidentService = IncidentService();

  bool _isAnonymous = false;
  bool _isPublic = false;
  bool _isSubmitting = false;
  int _severity = 3;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationDescriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitIncident() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final incidentLocation = await _captureIncidentLocation();
      final incident = await _incidentService.createIncident(
        Incident(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          incidentDate: DateTime.now().toUtc(),
          location: incidentLocation,
          locationDescription:
              _locationDescriptionController.text.trim().isEmpty
                  ? null
                  : _locationDescriptionController.text.trim(),
          severity: _severity,
          isAnonymous: _isAnonymous,
          isPublic: _isPublic,
        ),
      );
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incident report saved successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      dynamic triage;
      Object? triageError;
      try {
        final hasAiFullAccess = await _incidentService.hasAiFullAccess();
        triage = await _incidentService.triageIncident(
          incident.id!,
          dryRun: !hasAiFullAccess,
        );
      } catch (error) {
        triageError = error;
      }

      setState(() {
        _isSubmitting = false;
      });

      if (!mounted) {
        return;
      }

      if (triage != null) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(AppText.text(context, 'incident_submitted')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${AppText.text(context, 'urgency')}: ${triage.urgency}'),
                if (triage.riskScore != null)
                  Text(
                      '${AppText.text(context, 'risk_score')}: ${triage.riskScore}'),
                Text(
                    '${AppText.text(context, 'audit_id')}: ${triage.auditId ?? AppText.text(context, 'not_available')}'),
                const SizedBox(height: 12),
                Text('${AppText.text(context, 'recommended_actions')}:'),
                const SizedBox(height: 8),
                ...triage.recommendedActions.map((action) => Text('• $action')),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppText.text(context, 'close')),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Incident saved, but AI triage failed: $triageError'),
            backgroundColor: Colors.orange,
          ),
        );
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '${AppText.text(context, 'failed_submit_incident')}: $error'),
        ),
      );
    }
  }

  Future<Map<String, dynamic>?> _captureIncidentLocation() async {
    final locationProvider = context.read<LocationProvider>();
    await locationProvider.getCurrentLocation();

    var location = locationProvider.getLocationJson();
    if (location != null || !mounted) {
      return location;
    }

    final shouldOpenSettings = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location not available'),
        content: Text(
          'To attach your current location to this incident, enable location services and permission.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continue without location'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open location settings'),
          ),
        ],
      ),
    );

    if (shouldOpenSettings == true) {
      final error = (locationProvider.errorMessage ?? '').toLowerCase();
      bool openedSettings;
      if (error.contains('disabled')) {
        openedSettings = await locationProvider.openDeviceLocationSettings();
      } else {
        openedSettings = await locationProvider.openAppPermissionSettings();
      }

      if (!openedSettings && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Open browser site settings and allow location access for this app.',
            ),
          ),
        );
      }

      await locationProvider.getCurrentLocation();
      location = locationProvider.getLocationJson();
    }

    return location;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text(AppText.text(context, 'report_incident_title'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: AppText.text(context, 'incident_title'),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppText.text(
                        context, 'validation_incident_title_required');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: AppText.text(context, 'description'),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppText.text(
                        context, 'validation_incident_description_required');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationDescriptionController,
                decoration: InputDecoration(
                  labelText:
                      AppText.text(context, 'location_description_optional'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _severity,
                decoration: InputDecoration(
                  labelText: AppText.text(context, 'severity'),
                  border: OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                      value: 1,
                      child:
                          Text('1 - ${AppText.text(context, 'severity_low')}')),
                  DropdownMenuItem(
                      value: 2,
                      child: Text(
                          '2 - ${AppText.text(context, 'severity_medium')}')),
                  DropdownMenuItem(
                      value: 3,
                      child: Text(
                          '3 - ${AppText.text(context, 'severity_high')}')),
                  DropdownMenuItem(
                      value: 4,
                      child: Text(
                          '4 - ${AppText.text(context, 'severity_critical')}')),
                  DropdownMenuItem(
                      value: 5,
                      child: Text(
                          '5 - ${AppText.text(context, 'severity_emergency')}')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _severity = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                value: _isAnonymous,
                onChanged: (value) {
                  setState(() {
                    _isAnonymous = value;
                  });
                },
                title: Text(AppText.text(context, 'report_anonymously')),
              ),
              SwitchListTile(
                value: _isPublic,
                onChanged: (value) {
                  setState(() {
                    _isPublic = value;
                  });
                },
                title: Text(AppText.text(context, 'allow_public_incident')),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitIncident,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(_isSubmitting
                    ? AppText.text(context, 'submitting')
                    : AppText.text(context, 'submit_and_triage')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
