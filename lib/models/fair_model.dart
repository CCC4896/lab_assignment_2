class Fair {
  final String name;
  final double latitude;
  final double longitude;
  final int points;
  final double radius;

  Fair({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.points,
    this.radius = 50, 
  });
}