import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/authority_stations.dart';
import '../../providers/location_provider.dart';
import '../../utils/app_text.dart';

class AuthoritiesListScreen extends StatefulWidget {
  const AuthoritiesListScreen({super.key});

  @override
  State<AuthoritiesListScreen> createState() => _AuthoritiesListScreenState();
}

class _AuthoritiesListScreenState extends State<AuthoritiesListScreen> {
  List<_AuthorityDistance> _stations = [];

  @override
  void initState() {
    super.initState();
    _loadStations();
  }

  Future<void> _loadStations() async {
    final locationProvider = context.read<LocationProvider>();
    await locationProvider.getCurrentLocation();

    if (!mounted) {
      return;
    }

    final position = locationProvider.currentPosition;
    if (position == null) {
      setState(() {
        _stations = authorityStations
            .map((station) => _AuthorityDistance(station, null))
            .toList();
      });
      return;
    }

    final sorted = authorityStations.map((station) {
      final distanceKm = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            station.latitude,
            station.longitude,
          ) /
          1000;
      return _AuthorityDistance(station, distanceKm);
    }).toList()
      ..sort((a, b) {
        final left = a.distanceKm ?? double.infinity;
        final right = b.distanceKm ?? double.infinity;
        return left.compareTo(right);
      });

    setState(() {
      _stations = sorted;
    });
  }

  Future<void> _callStation(String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'hotline_call_failed'))),
      );
    }
  }

  Future<void> _openDirections(AuthorityStation station) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${station.latitude},${station.longitude}&travelmode=driving',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.text(context, 'map_launch_failed'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.text(context, 'authorities_list')),
        actions: [
          IconButton(
            tooltip: AppText.text(context, 'open_map'),
            onPressed: () => Navigator.pushNamed(context, '/authorities-map'),
            icon: const Icon(Icons.map_outlined),
          ),
        ],
      ),
      body: _stations.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _stations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = _stations[index];
                final distanceLabel = item.distanceKm == null
                    ? AppText.text(context, 'location_access_error')
                    : '${item.distanceKm!.toStringAsFixed(1)} ${AppText.text(context, 'distance_km')}';

                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    title: Text(item.station.name),
                    subtitle:
                        Text('${item.station.phoneNumber}\n$distanceLabel'),
                    isThreeLine: true,
                    trailing: Wrap(
                      spacing: 4,
                      children: [
                        IconButton(
                          tooltip: AppText.text(context, 'call_station'),
                          onPressed: () =>
                              _callStation(item.station.phoneNumber),
                          icon: const Icon(Icons.call),
                        ),
                        IconButton(
                          tooltip: AppText.text(context, 'directions'),
                          onPressed: () => _openDirections(item.station),
                          icon: const Icon(Icons.directions),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _AuthorityDistance {
  const _AuthorityDistance(this.station, this.distanceKm);

  final AuthorityStation station;
  final double? distanceKm;
}
