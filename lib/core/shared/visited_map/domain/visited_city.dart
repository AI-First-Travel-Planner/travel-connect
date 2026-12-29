/// Một thành phố đã tới, kèm ảnh đại diện cho ghim.
class VisitedCity {
  const VisitedCity({required this.name, required this.lat, required this.lng, this.photo});

  final String name;
  final double lat;
  final double lng;
  final String? photo;
}
