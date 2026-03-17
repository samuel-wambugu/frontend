import 'package:flutter/material.dart';

import '../../models/emergency_contact.dart';
import '../../services/alert_service.dart';
import '../../utils/app_text.dart';

enum _ContactsFilterTab { all, trusted, primary }

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  static const List<String> _relationshipOptions = [
    'Family',
    'Spouse',
    'Parent',
    'Sibling',
    'Friend',
    'Neighbor',
    'Colleague',
    'Guardian',
    'Other',
  ];

  final AlertService _alertService = AlertService();
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _relationshipController = TextEditingController();
  final _searchController = TextEditingController();

  String? _selectedRelationship;

  List<EmergencyContact> _contacts = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _relationshipController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadContacts() async {
    try {
      final contacts = await _alertService.getEmergencyContacts();
      if (!mounted) {
        return;
      }
      setState(() {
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppText.textNoListen(context, 'contacts_load_failed')),
        ),
      );
    }
  }

  Future<void> _saveContact({EmergencyContact? editing}) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final payload = EmergencyContact(
      id: editing?.id,
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      relationship: _relationshipController.text.trim(),
      isPrimary: editing?.isPrimary ?? false,
      isTrustedCircle: editing?.isTrustedCircle ?? false,
      isActive: editing?.isActive ?? true,
    );

    try {
      if (editing == null) {
        await _alertService.createEmergencyContact(payload);
      } else {
        await _alertService.updateEmergencyContact(
            editing.id!, payload.toJson());
      }
      if (!mounted) {
        return;
      }
      Navigator.pop(context);
      await _loadContacts();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            editing == null
                ? 'Emergency contact saved successfully.'
                : 'Emergency contact updated successfully.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppText.textNoListen(context, 'contact_save_failed')}: $error',
          ),
        ),
      );
    }
  }

  Future<void> _deleteContact(EmergencyContact contact) async {
    final confirmed = await _showConfirmDialog(
      title: AppText.textNoListen(context, 'confirm_delete_contact_title'),
      message: AppText.textNoListen(context, 'confirm_delete_contact_message'),
      confirmLabel: AppText.textNoListen(context, 'delete_contact'),
    );
    if (!confirmed) {
      return;
    }

    try {
      await _alertService.deleteEmergencyContact(contact.id!);
      await _loadContacts();
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppText.textNoListen(context, 'contact_delete_failed')),
        ),
      );
    }
  }

  Future<void> _setPrimary(EmergencyContact contact) async {
    final confirmed = await _showConfirmDialog(
      title: AppText.textNoListen(context, 'confirm_set_primary_title'),
      message: AppText.textNoListen(context, 'confirm_set_primary_message'),
      confirmLabel: AppText.textNoListen(context, 'set_primary_contact'),
    );
    if (!confirmed) {
      return;
    }

    try {
      await _alertService.setPrimaryEmergencyContact(contact.id!);
      await _loadContacts();
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppText.textNoListen(context, 'contact_primary_failed')),
        ),
      );
    }
  }

  Future<void> _toggleTrusted(EmergencyContact contact, bool value) async {
    try {
      await _alertService.updateEmergencyContact(contact.id!, {
        'is_trusted_circle': value,
      });
      await _loadContacts();
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.textNoListen(context, 'trusted_circle_update_failed'),
          ),
        ),
      );
    }
  }

  Future<void> _notifyTrustedCircleBulk() async {
    try {
      final result = await _alertService.notifyTrustedCircleContacts();
      if (!mounted) {
        return;
      }
      final sent = result['sent'] ?? 0;
      final failed = result['failed'] ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppText.textNoListen(context, 'trusted_circle_bulk_notified')}: $sent sent, $failed failed',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.textNoListen(context, 'trusted_circle_bulk_notify_failed'),
          ),
        ),
      );
    }
  }

  Future<void> _clearTrustedCircleBulk() async {
    final confirmed = await _showConfirmDialog(
      title:
          AppText.textNoListen(context, 'confirm_clear_trusted_circle_title'),
      message:
          AppText.textNoListen(context, 'confirm_clear_trusted_circle_message'),
      confirmLabel:
          AppText.textNoListen(context, 'clear_trusted_circle_action'),
    );
    if (!confirmed) {
      return;
    }

    try {
      final cleared = await _alertService.clearTrustedCircleContacts();
      await _loadContacts();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppText.textNoListen(context, 'trusted_circle_bulk_cleared')}: $cleared',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.textNoListen(context, 'trusted_circle_bulk_clear_failed'),
          ),
        ),
      );
    }
  }

  Future<bool> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppText.text(context, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  List<EmergencyContact> _filteredContacts(_ContactsFilterTab tab) {
    final query = _searchQuery.trim().toLowerCase();

    return _contacts.where((contact) {
      final passesTab = switch (tab) {
        _ContactsFilterTab.all => true,
        _ContactsFilterTab.trusted => contact.isTrustedCircle,
        _ContactsFilterTab.primary => contact.isPrimary,
      };

      if (!passesTab) {
        return false;
      }

      if (query.isEmpty) {
        return true;
      }

      final haystack = [
        contact.name,
        contact.phoneNumber,
        contact.relationship,
        contact.email ?? '',
      ].join(' ').toLowerCase();

      return haystack.contains(query);
    }).toList();
  }

  Widget _buildContactsList(_ContactsFilterTab tab) {
    final items = _filteredContacts(tab);
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (tab == _ContactsFilterTab.trusted)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: items.isEmpty ? null : _notifyTrustedCircleBulk,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label:
                      Text(AppText.text(context, 'notify_all_trusted_circle')),
                ),
                OutlinedButton.icon(
                  onPressed: items.isEmpty ? null : _clearTrustedCircleBulk,
                  icon: const Icon(Icons.clear_all),
                  label: Text(
                      AppText.text(context, 'clear_trusted_circle_action')),
                ),
              ],
            ),
          ),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 120),
            child: Center(
              child: Text(AppText.text(context, 'no_contacts_match_filter')),
            ),
          )
        else
          ...items.map((contact) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Row(
                  children: [
                    Expanded(child: Text(contact.name)),
                    if (contact.isTrustedCircle)
                      Chip(
                        label:
                            Text(AppText.text(context, 'trusted_circle_tab')),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                subtitle: Text(
                  '${contact.phoneNumber}\n${contact.relationship}',
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _openEditor(editing: contact);
                    } else if (value == 'delete') {
                      _deleteContact(contact);
                    } else if (value == 'primary') {
                      _setPrimary(contact);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(AppText.text(context, 'edit_contact')),
                    ),
                    PopupMenuItem(
                      value: 'primary',
                      child: Text(AppText.text(context, 'set_primary_contact')),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(AppText.text(context, 'delete_contact')),
                    ),
                  ],
                ),
                leading: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (contact.isPrimary)
                      const Icon(Icons.star, color: Color(0xFFEAB308)),
                    Switch(
                      value: contact.isTrustedCircle,
                      onChanged: (value) => _toggleTrusted(contact, value),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  void _openEditor({EmergencyContact? editing}) {
    _nameController.text = editing?.name ?? '';
    _phoneController.text = editing?.phoneNumber ?? '';
    _emailController.text = editing?.email ?? '';
    _relationshipController.text = editing?.relationship ?? '';
    final existingRelationship = _relationshipController.text.trim();
    _selectedRelationship =
        existingRelationship.isEmpty ? null : existingRelationship;
    final relationshipOptions = List<String>.from(_relationshipOptions);
    if (_selectedRelationship != null &&
        !relationshipOptions.contains(_selectedRelationship)) {
      relationshipOptions.add(_selectedRelationship!);
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                editing == null
                    ? AppText.text(context, 'add_contact')
                    : AppText.text(context, 'edit_contact'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: AppText.text(context, 'contact_name'),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppText.text(context, 'contact_name_required');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: AppText.text(context, 'contact_phone'),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppText.text(context, 'contact_phone_required');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: AppText.text(context, 'contact_email_optional'),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedRelationship,
                decoration: InputDecoration(
                  labelText: AppText.text(context, 'contact_relationship'),
                  border: const OutlineInputBorder(),
                ),
                items: relationshipOptions
                    .map(
                      (value) => DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  _selectedRelationship = value;
                  _relationshipController.text = value ?? '';
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppText.text(
                        context, 'contact_relationship_required');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => _saveContact(editing: editing),
                child: Text(AppText.text(context, 'save')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppText.text(context, 'emergency_contacts'))),
      body: RefreshIndicator(
        onRefresh: _loadContacts,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _contacts.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 120),
                      Center(
                        child: Text(AppText.text(context, 'no_contacts_found')),
                      ),
                    ],
                  )
                : DefaultTabController(
                    length: 3,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                            },
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search),
                              labelText:
                                  AppText.text(context, 'search_contacts'),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        TabBar(
                          isScrollable: true,
                          tabs: [
                            Tab(text: AppText.text(context, 'all_contacts')),
                            Tab(
                                text: AppText.text(
                                    context, 'trusted_circle_tab')),
                            Tab(
                                text: AppText.text(
                                    context, 'primary_contacts_tab')),
                          ],
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              _buildContactsList(_ContactsFilterTab.all),
                              _buildContactsList(_ContactsFilterTab.trusted),
                              _buildContactsList(_ContactsFilterTab.primary),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
