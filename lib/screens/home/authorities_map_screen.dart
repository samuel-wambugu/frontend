import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/authority_stations.dart';
import '../../providers/location_provider.dart';
import '../../utils/app_text.dart';

class AuthoritiesMapScreen extends StatefulWidget {
  const AuthoritiesMapScreen({super.key});

  @override
  State<AuthoritiesMapScreen> createState() => _AuthoritiesMapScreenState();
}

class _AuthoritiesMapScreenState extends State<AuthoritiesMapScreen> {
  late CameraPosition _initialCamera;
  Set<Marker> _markers = {};
  List<_AuthorityDistance> _nearestAuthorities = [];

  @override
  void initState() {
    super.initState();
    _initialCamera =
        const CameraPosition(target: LatLng(-0.6769, 34.7796), zoom: 12);
    _loadNearbyAuthorities();
  }

  Future<void> _loadNearbyAuthorities() async {
    final locationProvider = context.read<LocationProvider>();
    await locationProvider.getCurrentLocation();

    if (!mounted) {
      return;
    }

    final position = locationProvider.currentPosition;
    if (position == null) {
      return;
    }

    final userLatLng = LatLng(position.latitude, position.longitude);

    final distances = authorityStations.map((authority) {
      final meters = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        authority.latitude,
        authority.longitude,
      );
      return _AuthorityDistance(authority, meters / 1000);
    }).toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

    final nearest = distances.take(5).toList();

    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('user-location'),
        position: userLatLng,
        infoWindow: InfoWindow(title: AppText.text(context, 'you_are_here')),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
      ...nearest.map(
        (item) => Marker(
          markerId: MarkerId(item.authority.name),
          position: LatLng(item.authority.latitude, item.authority.longitude),
          infoWindow: InfoWindow(
            title: item.authority.name,
            snippet: '${item.distanceKm.toStringAsFixed(1)} km',
          ),
        ),
      ),
    };

    setState(() {
      _initialCamera = CameraPosition(target: userLatLng, zoom: 12.5);
      _markers = markers;
      _nearestAuthorities = nearest;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.text(context, 'authorities_map')),
        actions: [
          IconButton(
            tooltip: AppText.text(context, 'authorities_list'),
            onPressed: () => Navigator.pushNamed(context, '/authorities-list'),
            icon: const Icon(Icons.list_alt),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GoogleMap(
              initialCameraPosition: _initialCamera,
              markers: _markers,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppText.text(context, 'nearest_authorities'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (_nearestAuthorities.isEmpty)
                  Text(AppText.text(context, 'location_access_error'))
                else
                  ..._nearestAuthorities.map((item) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.authority.name),
                        subtitle: Text(
                          '${item.distanceKm.toStringAsFixed(1)} km',
                        ),
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthorityDistance {
  const _AuthorityDistance(this.authority, this.distanceKm);

  final AuthorityStation authority;
  final double distanceKm;
}
