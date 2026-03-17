class AuthorityStation {
  const AuthorityStation({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
  });

  final String name;
  final double latitude;
  final double longitude;
  final String phoneNumber;
}

const List<AuthorityStation> authorityStations = [
  AuthorityStation(
    name: 'Kisii Central Police Station',
    latitude: -0.6797,
    longitude: 34.7793,
    phoneNumber: '+254709000101',
  ),
  AuthorityStation(
    name: 'Suneka Police Station',
    latitude: -0.7078,
    longitude: 34.7648,
    phoneNumber: '+254709000102',
  ),
  AuthorityStation(
    name: 'Ogembo Police Station',
    latitude: -0.8005,
    longitude: 34.7254,
    phoneNumber: '+254709000103',
  ),
  AuthorityStation(
    name: 'Nyamarambe Police Station',
    latitude: -0.8611,
    longitude: 34.7376,
    phoneNumber: '+254709000104',
  ),
  AuthorityStation(
    name: 'Keroka Police Station',
    latitude: -0.7735,
    longitude: 34.9464,
    phoneNumber: '+254709000105',
  ),
  AuthorityStation(
    name: 'Nyamira Police Station',
    latitude: -0.5661,
    longitude: 34.9350,
    phoneNumber: '+254709000106',
  ),
  AuthorityStation(
    name: 'Rongo Police Station',
    latitude: -0.7523,
    longitude: 34.5984,
    phoneNumber: '+254709000107',
  ),
  AuthorityStation(
    name: 'Kericho Police Station',
    latitude: -0.3676,
    longitude: 35.2831,
    phoneNumber: '+254709000108',
  ),
];
