import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:async';

class SensorProvider with ChangeNotifier {
  bool _isMonitoring = false;
  double _accelerometerThreshold = 15.0; // m/s²
  StreamSubscription? _accelerometerSubscription;

  bool get isMonitoring => _isMonitoring;
  double get accelerometerThreshold => _accelerometerThreshold;

  void startMonitoring() {
    if (_isMonitoring) return;

    _isMonitoring = true;
    notifyListeners();

    _accelerometerSubscription =
        accelerometerEventStream().listen((AccelerometerEvent event) {
      // Calculate total acceleration
      double totalAcceleration =
          _calculateTotalAcceleration(event.x, event.y, event.z);

      // Check if threshold exceeded (possible fall or shake)
      if (totalAcceleration > _accelerometerThreshold) {
        _onEmergencyDetected('High acceleration detected');
      }
    });
  }

  void stopMonitoring() {
    _isMonitoring = false;
    _accelerometerSubscription?.cancel();
    notifyListeners();
  }

  double _calculateTotalAcceleration(double x, double y, double z) {
    return (x * x + y * y + z * z).abs();
  }

  void _onEmergencyDetected(String reason) {
    // This will trigger emergency alert
    debugPrint('EMERGENCY DETECTED: $reason');
    // You can call alert service here
  }

  void updateThreshold(double threshold) {
    _accelerometerThreshold = threshold;
    notifyListeners();
  }

  @override
  void dispose() {
    _accelerometerSubscription?.cancel();
    super.dispose();
  }
}
