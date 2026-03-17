import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/safety_chatbot_response.dart';
import '../../providers/app_language_provider.dart';
import '../../providers/app_settings_provider.dart';
import '../../services/incident_service.dart';
import '../../utils/app_text.dart';
import '../profile/owner_inbox_thread_screen.dart';

class SafetyChatbotScreen extends StatefulWidget {
  const SafetyChatbotScreen({super.key});

  @override
  State<SafetyChatbotScreen> createState() => _SafetyChatbotScreenState();
}

class _SafetyChatbotScreenState extends State<SafetyChatbotScreen> {
  static const String _historyStorageKey = 'safety_chatbot_history';

  final IncidentService _incidentService = IncidentService();
  final TextEditingController _controller = TextEditingController();
  final List<_ChatItem> _messages = [];
  List<String> _quickReplies = [];
  SafetyChatbotResponse? _lastBotResponse;

  bool _isSending = false;
  bool _isContactingOwner = false;

  @override
  void initState() {
    super.initState();
    _quickReplies = _defaultQuickReplies('en');
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final raw = _controller.text.trim();
    if (raw.isEmpty || _isSending) {
      return;
    }

    setState(() {
      _messages.add(_ChatItem(isUser: true, text: raw));
      _isSending = true;
      _controller.clear();
    });
    _persistHistory();

    try {
      final languageCode = context.read<AppLanguageProvider>().languageCode;
      final response = await _incidentService.fetchSafetyTips(
        message: raw,
        language: languageCode,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _lastBotResponse = response;
        _quickReplies = response.quickReplies;
        _messages.add(_ChatItem(
          isUser: false,
          text: _composeBotText(response),
          escalateToEmergency: response.escalateToEmergency,
        ));
      });
      _persistHistory();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.add(_ChatItem(
          isUser: false,
          text: AppText.textNoListen(context, 'safety_assistant_fetch_failed'),
          escalateToEmergency: true,
        ));
      });
      _persistHistory();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '${AppText.textNoListen(context, 'safety_assistant_error')}: $error'),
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

  String _composeBotText(SafetyChatbotResponse response) {
    final buffer = StringBuffer();
    buffer.writeln(response.reply);
    buffer.writeln();
    buffer.writeln(AppText.textNoListen(context, 'safety_tips_label'));
    for (final tip in response.tips) {
      buffer.writeln('- $tip');
    }
    buffer.writeln();
    buffer.writeln(AppText.textNoListen(context, 'immediate_steps_label'));
    for (final step in response.immediateSteps) {
      buffer.writeln('- $step');
    }
    buffer.writeln();
    buffer.writeln(response.disclaimer);
    return buffer.toString().trim();
  }

  Future<void> _contactOwner() async {
    if (_isContactingOwner) {
      return;
    }

    String latestUserMessage = '';
    for (final item in _messages.reversed) {
      if (item.isUser) {
        latestUserMessage = item.text;
        break;
      }
    }
    if (latestUserMessage.isEmpty) {
      latestUserMessage = _controller.text.trim();
    }
    if (latestUserMessage.isEmpty) {
      latestUserMessage =
          AppText.textNoListen(context, 'contact_owner_default_message');
    }

    setState(() {
      _isContactingOwner = true;
    });

    try {
      final result = await _incidentService.contactAiOwner(
        message: latestUserMessage,
        conversationSummary: _lastBotResponse?.reply ?? '',
      );
      if (!mounted) {
        return;
      }
      final owners = result['owners_contacted'] ?? 0;
      final threadId = result['thread_id'] as int?;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppText.textNoListen(context, 'contact_owner_success')}: $owners',
          ),
        ),
      );
      if (threadId != null) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OwnerInboxThreadScreen(threadId: threadId),
          ),
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppText.textNoListen(context, 'contact_owner_failed')}: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isContactingOwner = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.watch<AppLanguageProvider>().languageCode;
    final settingsProvider = context.watch<AppSettingsProvider>();
    final hotlineNumber = _lastBotResponse?.hotlineNumber.isNotEmpty == true
        ? _lastBotResponse!.hotlineNumber
        : settingsProvider.hotlineNumber;
    final quickReplies = _lastBotResponse == null
        ? _defaultQuickReplies(languageCode)
        : _quickReplies;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.text(context, 'safety_assistant')),
        actions: [
          IconButton(
            tooltip: AppText.text(context, 'export_history'),
            onPressed: _messages.isEmpty ? null : _exportHistory,
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: AppText.text(context, 'clear_history'),
            onPressed: _messages.isEmpty ? null : _clearHistory,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          if (quickReplies.isNotEmpty)
            SizedBox(
              height: 58,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                scrollDirection: Axis.horizontal,
                itemCount: quickReplies.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final prompt = quickReplies[index];
                  return ActionChip(
                    label: Text(prompt),
                    onPressed: _isSending
                        ? null
                        : () {
                            _controller.text = prompt;
                            _send();
                          },
                  );
                },
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final item = _messages[index];
                return Align(
                  alignment: item.isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 320),
                    decoration: BoxDecoration(
                      color: item.isUser
                          ? Theme.of(context).colorScheme.primary
                          : (item.escalateToEmergency
                              ? const Color(0xFFFFE3E3)
                              : const Color(0xFFF1F5F9)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      item.text,
                      style: TextStyle(
                        color: item.isUser
                            ? Colors.white
                            : const Color(0xFF0F172A),
                        height: 1.35,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_lastBotResponse != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () => Navigator.pushNamed(context, '/emergency'),
                    icon: const Icon(Icons.warning_amber_rounded),
                    label: Text(_lastBotResponse!.emergencyActionLabel),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/create-incident'),
                    icon: const Icon(Icons.report_gmailerrorred),
                    label: Text(_lastBotResponse!.incidentActionLabel),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: hotlineNumber.isEmpty
                        ? null
                        : () => _callHotline(hotlineNumber),
                    icon: const Icon(Icons.call),
                    label: Text(_lastBotResponse!.hotlineActionLabel),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isContactingOwner ? null : _contactOwner,
                    icon: _isContactingOwner
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.support_agent),
                    label: Text(AppText.text(context, 'contact_ai_owner')),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText:
                          AppText.text(context, 'safety_assistant_input_hint'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: _isSending ? null : _send,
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
        ],
      ),
    );
  }

  List<String> _defaultQuickReplies(String languageCode) {
    if (languageCode == 'sw') {
      return const [
        'Ninafuatwa sasa',
        'Nahitaji vidokezo vya ushahidi',
        'Ninahisi sina usalama sasa',
        'Nisaidie usalama wa simu',
      ];
    }
    return const [
      'I am being followed',
      'Need evidence tips',
      'I feel unsafe right now',
      'Help with digital safety',
    ];
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyStorageKey);

    if (raw == null || raw.isEmpty) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.add(
          _ChatItem(
            isUser: false,
            text: AppText.textNoListen(context, 'safety_assistant_intro'),
          ),
        );
      });
      return;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final loaded = decoded
          .whereType<Map>()
          .map((item) => _ChatItem.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      if (!mounted) {
        return;
      }

      setState(() {
        _messages
          ..clear()
          ..addAll(loaded.isEmpty
              ? [
                  _ChatItem(
                    isUser: false,
                    text:
                        AppText.textNoListen(context, 'safety_assistant_intro'),
                  ),
                ]
              : loaded);
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.add(
          _ChatItem(
            isUser: false,
            text: AppText.textNoListen(context, 'safety_assistant_intro'),
          ),
        );
      });
    }
  }

  Future<void> _persistHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_messages.map((m) => m.toJson()).toList());
    await prefs.setString(_historyStorageKey, encoded);
  }

  Future<void> _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyStorageKey);

    if (!mounted) {
      return;
    }

    setState(() {
      _messages
        ..clear()
        ..add(
          _ChatItem(
            isUser: false,
            text: AppText.textNoListen(context, 'safety_assistant_intro'),
          ),
        );
      _lastBotResponse = null;
      _quickReplies = _defaultQuickReplies(
        context.read<AppLanguageProvider>().languageCode,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(AppText.textNoListen(context, 'chat_history_cleared'))),
    );
  }

  Future<void> _exportHistory() async {
    if (_messages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(AppText.textNoListen(context, 'history_export_empty'))),
      );
      return;
    }

    final content = _messages
        .map((item) => '${item.isUser ? 'User' : 'Assistant'}: ${item.text}')
        .join('\n\n');

    await SharePlus.instance.share(
      ShareParams(
        text: content,
        subject: AppText.textNoListen(context, 'history_export_title'),
      ),
    );
  }

  Future<void> _callHotline(String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(AppText.textNoListen(context, 'hotline_call_failed'))),
      );
    }
  }
}

class _ChatItem {
  const _ChatItem({
    required this.isUser,
    required this.text,
    this.escalateToEmergency = false,
  });

  final bool isUser;
  final String text;
  final bool escalateToEmergency;

  Map<String, dynamic> toJson() {
    return {
      'isUser': isUser,
      'text': text,
      'escalateToEmergency': escalateToEmergency,
    };
  }

  static _ChatItem fromJson(Map<String, dynamic> json) {
    return _ChatItem(
      isUser: json['isUser'] as bool? ?? false,
      text: json['text'] as String? ?? '',
      escalateToEmergency: json['escalateToEmergency'] as bool? ?? false,
    );
  }
}
