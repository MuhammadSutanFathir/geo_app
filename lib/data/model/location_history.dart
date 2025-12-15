class LocationHistory {
  final int? id;
  final String date;
  final double latitude;
  final double longitude;
  final String address;

  LocationHistory({
    this.id,
    required this.date,
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
    };
  }

  factory LocationHistory.fromJson(Map<String, dynamic> json) {
    return LocationHistory(
      id: json['id'],
      date: json['date'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      address: json['address'],
    );
  }
}
