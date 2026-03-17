import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_language_provider.dart';
import '../../providers/app_settings_provider.dart';
import '../../services/alert_service.dart';
import '../../services/incident_service.dart';
import '../../utils/app_text.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _hotlineController;
  final IncidentService _incidentService = IncidentService();
  final AlertService _alertService = AlertService();

  bool _isCheckingAiAccess = false;
  bool _isRemovingSelfFromContacts = false;
  bool? _hasAiFullAccess;
  String? _aiAccessError;

  Future<void> _removeSelfFromEmergencyContacts() async {
    if (_isRemovingSelfFromContacts) {
      return;
    }

    setState(() {
      _isRemovingSelfFromContacts = true;
    });

    try {
      final removed = await _alertService.removeSelfFromEmergencyContacts();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Removed from $removed emergency contact list(s).'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to remove self: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRemovingSelfFromContacts = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _hotlineController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAiAccess();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hotlineController.text = context.read<AppSettingsProvider>().hotlineNumber;
  }

  @override
  void dispose() {
    _hotlineController.dispose();
    super.dispose();
  }

  Future<void> _refreshAiAccess() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isCheckingAiAccess = true;
      _aiAccessError = null;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.user?.isOwner == true) {
        if (!mounted) {
          return;
        }
        setState(() {
          _hasAiFullAccess = true;
          _isCheckingAiAccess = false;
        });
        return;
      }

      final hasAccess = await _incidentService.hasAiFullAccess();
      if (!mounted) {
        return;
      }
      setState(() {
        _hasAiFullAccess = hasAccess;
        _isCheckingAiAccess = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isCheckingAiAccess = false;
        _aiAccessError = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = context.watch<AppLanguageProvider>();
    final settingsProvider = context.watch<AppSettingsProvider>();
    final authProvider = context.watch<AuthProvider>();
    final isOwner = authProvider.user?.isOwner == true;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.text(context, 'settings_title')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'AI Access',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh AI access status',
                        onPressed:
                            _isCheckingAiAccess ? null : _refreshAiAccess,
                        icon: _isCheckingAiAccess
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isOwner
                        ? 'Owner account detected. You can grant or revoke full AI access for users.'
                        : (_hasAiFullAccess == true
                            ? 'Full AI features are enabled on your account.'
                            : 'Full AI features are currently restricted. Basic AI safety guidance is still available.'),
                  ),
                  if (_aiAccessError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _aiAccessError!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed:
                            _isCheckingAiAccess ? null : _refreshAiAccess,
                        icon: const Icon(Icons.verified_user_outlined),
                        label: Text(_hasAiFullAccess == true
                            ? 'Access granted'
                            : 'Check access'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.pushNamed(context, '/safety-assistant');
                        },
                        icon: const Icon(Icons.support_agent),
                        label: Text(isOwner
                            ? 'Open Safety Assistant'
                            : 'Request owner approval'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppText.text(context, 'language'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: languageProvider.languageCode,
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'sw', child: Text('Kiswahili')),
                    ],
                    onChanged: (value) async {
                      if (value != null) {
                        await context
                            .read<AppLanguageProvider>()
                            .setLanguage(value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppText.text(context, 'theme_mode'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<ThemeMode>(
                    value: settingsProvider.themeMode,
                    items: [
                      DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text(AppText.text(context, 'theme_system'))),
                      DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text(AppText.text(context, 'theme_light'))),
                      DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text(AppText.text(context, 'theme_dark'))),
                    ],
                    onChanged: (value) async {
                      if (value != null) {
                        await context
                            .read<AppSettingsProvider>()
                            .setThemeMode(value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppText.text(context, 'hotline_number'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _hotlineController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.save),
                        onPressed: () async {
                          await context
                              .read<AppSettingsProvider>()
                              .setHotlineNumber(_hotlineController.text.trim());
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text(AppText.text(context, 'saved'))),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isRemovingSelfFromContacts
                ? null
                : _removeSelfFromEmergencyContacts,
            icon: _isRemovingSelfFromContacts
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.person_remove_alt_1_outlined),
            label: Text(_isRemovingSelfFromContacts
                ? 'Removing...'
                : 'Remove Me From Emergency Contact Lists'),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              value: settingsProvider.notificationsEnabled,
              onChanged: (value) async {
                await context
                    .read<AppSettingsProvider>()
                    .setNotificationsEnabled(value);
              },
              title: Text(AppText.text(context, 'push_notifications')),
              subtitle: Text(AppText.text(context, 'safety_updates')),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              value: settingsProvider.stealthModeEnabled,
              onChanged: (value) async {
                await context
                    .read<AppSettingsProvider>()
                    .setStealthModeEnabled(value);
              },
              title: Text(AppText.text(context, 'stealth_mode')),
              subtitle: Text(AppText.text(context, 'stealth_mode_hint')),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              value: settingsProvider.hideSensitiveContent,
              onChanged: (value) async {
                await context
                    .read<AppSettingsProvider>()
                    .setHideSensitiveContent(value);
              },
              title: Text(AppText.text(context, 'hide_sensitive_content')),
              subtitle:
                  Text(AppText.text(context, 'hide_sensitive_content_hint')),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              value: settingsProvider.quickExitEnabled,
              onChanged: (value) async {
                await context
                    .read<AppSettingsProvider>()
                    .setQuickExitEnabled(value);
              },
              title: Text(AppText.text(context, 'quick_exit')),
              subtitle: Text(AppText.text(context, 'quick_exit_hint')),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: settingsProvider.quickExitEnabled
                ? () {
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil('/login', (route) => false);
                  }
                : null,
            icon: const Icon(Icons.visibility_off_outlined),
            label: Text(AppText.text(context, 'quick_hide_now')),
          ),
        ],
      ),
    );
  }
}
