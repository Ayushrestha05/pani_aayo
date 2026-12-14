class SavedLocation {
  const SavedLocation({
    this.id,
    required this.branch,
    required this.areaName,
    this.nameNe = '',
    this.lat,
    this.lng,
  });
  final int? id;
  final String branch;
  final String areaName;
  final String nameNe;
  final double? lat;
  final double? lng;

  factory SavedLocation.fromDb(Map<String, Object?> row) => SavedLocation(
    id: row['id'] as int?,
    branch: '${row['branch'] ?? ''}',
    areaName: '${row['area_name'] ?? ''}',
    nameNe: '${row['name_ne'] ?? ''}',
    lat: (row['lat'] as num?)?.toDouble(),
    lng: (row['lng'] as num?)?.toDouble(),
  );

  Map<String, Object?> toDb() => {
    'branch': branch,
    'area_name': areaName,
    'name_ne': nameNe,
    'lat': lat,
    'lng': lng,
  };

  String get query => areaName.isNotEmpty ? areaName : nameNe;
}
