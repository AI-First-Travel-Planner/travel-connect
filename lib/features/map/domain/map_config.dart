class MapConfig {
  const MapConfig({
    required this.tileUrlTemplate,
    required this.attributionText,
    required this.attributionUrl,
    required this.userAgentPackageName,
    required this.minZoom,
    required this.maxZoom,
  });

  final String tileUrlTemplate;
  final String attributionText;
  final String attributionUrl;
  final String userAgentPackageName;
  final double minZoom;
  final double maxZoom;

  static const openStreetMap = MapConfig(
    tileUrlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    attributionText: '© OpenStreetMap contributors',
    attributionUrl: 'https://www.openstreetmap.org/copyright',
    userAgentPackageName: 'com.travelconnect.afp',
    minZoom: 3,
    maxZoom: 19,
  );

  static const current = openStreetMap;
}
