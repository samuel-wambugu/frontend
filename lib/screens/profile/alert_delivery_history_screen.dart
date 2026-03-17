import 'package:flutter/material.dart';

import '../../services/alert_service.dart';

class AlertDeliveryHistoryScreen extends StatefulWidget {
  const AlertDeliveryHistoryScreen({super.key});

  @override
  State<AlertDeliveryHistoryScreen> createState() =>
      _AlertDeliveryHistoryScreenState();
}

class _AlertDeliveryHistoryScreenState
    extends State<AlertDeliveryHistoryScreen> {
  final AlertService _alertService = AlertService();
  late Future<List<dynamic>> _alertsFuture;

  @override
  void initState() {
    super.initState();
    _alertsFuture = _alertService.getRecentAlerts();
  }

  Future<void> _refresh() async {
    final alerts = await _alertService.getRecentAlerts();
    if (!mounted) {
      return;
    }
    setState(() {
      _alertsFuture = Future.value(alerts);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alert Delivery History'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<dynamic>>(
          future: _alertsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(snapshot.error.toString()),
                  ),
                ],
              );
            }

            final alerts = snapshot.data ?? const [];
            if (alerts.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('No alerts found yet.')),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final item = alerts[index] as Map<String, dynamic>;
                final id = item['id'] as int?;
                final type = (item['alert_type'] ?? 'unknown').toString();
                final status = (item['status'] ?? 'unknown').toString();
                final createdAt = (item['created_at'] ?? '').toString();
                final message = (item['message'] ?? '').toString();

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text('Alert #${id ?? '-'} • $type'),
                    subtitle: Text(
                      '$status\n$createdAt\n$message',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: id == null
                        ? null
                        : () => Navigator.pushNamed(
                              context,
                              '/emergency-alert-delivery',
                              arguments: id,
                            ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
