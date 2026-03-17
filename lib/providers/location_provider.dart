import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

/// Reverse-geocodes via OpenStreetMap Nominatim.
/// Nominatim usage policy: max 1 request/second, must set User-Agent.
class LocationProvider with ChangeNotifier {
  Position? _currentPosition;
  bool _isTracking = false;
  String? _errorMessage;
  String? _currentAddress;
  DateTime? _lastGeocodingTime;
  Position? _lastGeocodedPosition;
  // Stores the most recent position ever seen regardless of freshness.
  // Used by emergency dispatch so a slow GPS lock never silences the alert.
  Position? _bestEffortPosition;

  bool _isAddressValidForPosition(
    Position position, {
    double maxDistanceMeters = 150,
    Duration maxAddressAge = const Duration(minutes: 3),
  }) {
    if (_currentAddress == null || _currentAddress!.isEmpty) return false;
    if (_lastGeocodedPosition == null || _lastGeocodingTime == null) {
      return false;
    }

    final movedMeters = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      _lastGeocodedPosition!.latitude,
      _lastGeocodedPosition!.longitude,
    );
    if (movedMeters > maxDistanceMeters) return false;

    final age = DateTime.now().difference(_lastGeocodingTime!);
    if (age > maxAddressAge) return false;

    return true;
  }

  Position? get currentPosition => _currentPosition;
  bool get isTracking => _isTracking;
  String? get errorMessage => _errorMessage;
  String? get currentAddress => _currentAddress;

  /// Reverse-geocodes the current GPS position using OpenStreetMap Nominatim.
  Future<void> _resolveCurrentAddress() async {
    if (_currentPosition == null) {
      _currentAddress = null;
      return;
    }

    final current = _currentPosition!;

    // Respect Nominatim's rate limit: 1 request/second.
    // If we are still inside the cooldown window and moved far away, clear the
    // old address so we never show stale place names (e.g., old Nairobi address).
    final now = DateTime.now();
    if (_lastGeocodingTime != null &&
        now.difference(_lastGeocodingTime!).inSeconds < 3) {
      if (_lastGeocodedPosition != null) {
        final movedMeters = Geolocator.distanceBetween(
          current.latitude,
          current.longitude,
          _lastGeocodedPosition!.latitude,
          _lastGeocodedPosition!.longitude,
        );
        if (movedMeters > 150) {
          _currentAddress = null;
        }
      } else {
        _currentAddress = null;
      }
      return;
    }
    _lastGeocodingTime = now;

    try {
      final lat = current.latitude;
      final lon = current.longitude;
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=json&lat=$lat&lon=$lon&zoom=18&addressdetails=1',
      );

      final response = await http.get(uri, headers: {
        'User-Agent': 'GBVSafetyApp/1.0 (gbv-safety-application)',
        'Accept-Language': 'en',
      }).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        _currentAddress = (data['display_name'] as String?)?.trim();
        _lastGeocodedPosition = current;
      } else {
        _currentAddress = null;
      }
    } catch (_) {
      _currentAddress = null;
    }
  }

  Future<bool> requestPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _errorMessage = 'Location services are disabled.';
      notifyListeners();
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _errorMessage = 'Location permissions are denied';
        notifyListeners();
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _errorMessage = 'Location permissions are permanently denied';
      notifyListeners();
      return false;
    }

    return true;
  }

  Future<void> getCurrentLocation() async {
    try {
      bool hasPermission = await requestPermission();
      if (!hasPermission) {
        _currentPosition = null;
        _currentAddress = null;
        return;
      }

      // Try a fresh high-accuracy fix first, then gracefully fall back.
      // Clear previous address so stale place names are never reused if
      // reverse-geocoding is rate-limited or fails.
      _currentAddress = null;
      _currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      _bestEffortPosition = _currentPosition;
      await _resolveCurrentAddress();
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      try {
        final fallback = await Geolocator.getLastKnownPosition();
        if (fallback != null) {
          // Always keep the last-known position for emergency dispatch — even
          // a stale reading is vastly better than no location in a crisis.
          _bestEffortPosition = fallback;

          final nowUtc = DateTime.now().toUtc();
          final isRecent = nowUtc.difference(fallback.timestamp.toUtc()) <=
              const Duration(seconds: 90);
          final isAccurate = fallback.accuracy <= 120;

          if (isRecent && isAccurate) {
            _currentPosition = fallback;
            await _resolveCurrentAddress();
            _errorMessage =
                'Using last known location because a fresh GPS fix was not available.';
            notifyListeners();
            return;
          }
        }
      } catch (_) {
        // Keep original error message below.
      }

      _currentPosition = null;
      _currentAddress = null;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void startTracking() {
    _isTracking = true;
    notifyListeners();

    // 5-metre filter: re-geocodes address only when device moves meaningfully,
    // keeping Nominatim usage within policy while still providing live updates.
    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
      ),
    ).listen((Position position) async {
      _currentPosition = position;
      _bestEffortPosition = position;
      await _resolveCurrentAddress();
      notifyListeners();
    });
  }

  void stopTracking() {
    _isTracking = false;
    notifyListeners();
  }

  Map<String, dynamic>? getLocationJson({
    Duration maxAge = const Duration(seconds: 90),
    double maxAccuracyMeters = 120,
  }) {
    if (_currentPosition == null) return null;

    final position = _currentPosition!;
    final nowUtc = DateTime.now().toUtc();
    final timestampUtc = position.timestamp.toUtc();
    final age = nowUtc.difference(timestampUtc);

    if (age > maxAge) return null;
    if (position.accuracy > maxAccuracyMeters) return null;

    final hasFreshAddress = _isAddressValidForPosition(
      position,
      maxDistanceMeters: 150,
      maxAddressAge: const Duration(minutes: 3),
    );

    return {
      'latitude': position.latitude,
      'longitude': position.longitude,
      if (hasFreshAddress) 'address': _currentAddress,
      'address_fresh': hasFreshAddress,
      // OpenStreetMap link to exact emergency location
      'map_url':
          'https://www.openstreetmap.org/?mlat=${position.latitude}&mlon=${position.longitude}&zoom=17',
      'accuracy': position.accuracy,
      'timestamp': position.timestamp.toIso8601String(),
    };
  }

  /// Returns location payload for emergency alerts using relaxed thresholds.
  /// Prefers [_bestEffortPosition] (any position ever seen) over the strict
  /// [_currentPosition] so that a slow GPS lock or brief signal loss does not
  /// silence location data from emergency messages.
  Map<String, dynamic>? getBestEffortEmergencyLocationJson() {
    final position = _bestEffortPosition ?? _currentPosition;
    if (position == null) return null;

    final nowUtc = DateTime.now().toUtc();
    final age = nowUtc.difference(position.timestamp.toUtc());

    // Accept any position seen within the last 10 minutes.
    // A somewhat stale location is vastly more useful than no location.
    if (age > const Duration(minutes: 10)) return null;

    final String quality;
    if (age <= const Duration(seconds: 90) && position.accuracy <= 120) {
      quality = 'fresh';
    } else if (age <= const Duration(minutes: 5)) {
      quality = 'recent';
    } else {
      quality = 'stale';
    }

    final hasFreshAddress = quality == 'fresh' &&
        _isAddressValidForPosition(
          position,
          maxDistanceMeters: 150,
          maxAddressAge: const Duration(minutes: 3),
        );

    return {
      'latitude': position.latitude,
      'longitude': position.longitude,
      if (hasFreshAddress) 'address': _currentAddress,
      'address_fresh': hasFreshAddress,
      // Device's actual GPS coordinates linked to OpenStreetMap
      'map_url':
          'https://www.openstreetmap.org/?mlat=${position.latitude}&mlon=${position.longitude}&zoom=17',
      'accuracy': position.accuracy,
      'timestamp': position.timestamp.toIso8601String(),
      'location_quality': quality,
    };
  }

  Future<Map<String, dynamic>?> getStrictEmergencyLocationJson() async {
    // Step 1: try normal fresh capture.
    await getCurrentLocation();
    var location = getLocationJson(
      maxAge: const Duration(seconds: 30),
      maxAccuracyMeters: 60,
    );
    if (location != null) {
      location['location_quality'] = 'fresh';
      location['capture_mode'] = 'current_position';
      return location;
    }

    // Step 2: force a short high-accuracy stream capture to avoid stale cache.
    final streamed = await _captureFromHighAccuracyStream(
      timeout: const Duration(seconds: 12),
      maxAccuracyMeters: 80,
    );
    if (streamed != null) {
      _currentPosition = streamed;
      _bestEffortPosition = streamed;
      await _resolveCurrentAddress();
      notifyListeners();

      location = getLocationJson(
        maxAge: const Duration(seconds: 30),
        maxAccuracyMeters: 80,
      );
      if (location != null) {
        location['location_quality'] = 'fresh';
        location['capture_mode'] = 'high_accuracy_stream';
      }
      return location;
    }

    return null;
  }

  Future<Position?> _captureFromHighAccuracyStream({
    required Duration timeout,
    required double maxAccuracyMeters,
  }) async {
    StreamSubscription<Position>? sub;
    final completer = Completer<Position?>();
    Position? best;

    try {
      sub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 0,
        ),
      ).listen((position) {
        if (best == null || position.accuracy < best!.accuracy) {
          best = position;
        }
        if (position.accuracy <= maxAccuracyMeters && !completer.isCompleted) {
          completer.complete(position);
        }
      });

      Future.delayed(timeout, () {
        if (!completer.isCompleted) {
          completer.complete(best);
        }
      });

      final result = await completer.future;
      return result;
    } catch (_) {
      return best;
    } finally {
      await sub?.cancel();
    }
  }

  Future<bool> openDeviceLocationSettings() {
    if (kIsWeb) {
      _errorMessage =
          'Opening device location settings is not supported in the browser. Update permissions in your browser site settings.';
      notifyListeners();
      return Future.value(false);
    }

    return Geolocator.openLocationSettings().catchError((_) {
      _errorMessage =
          'Unable to open device location settings on this platform.';
      notifyListeners();
      return false;
    });
  }

  Future<bool> openAppPermissionSettings() {
    if (kIsWeb) {
      _errorMessage =
          'Opening app permission settings is not supported in the browser. Update location permission from browser settings.';
      notifyListeners();
      return Future.value(false);
    }

    return Geolocator.openAppSettings().catchError((_) {
      _errorMessage =
          'Unable to open app permission settings on this platform.';
      notifyListeners();
      return false;
    });
  }
}
