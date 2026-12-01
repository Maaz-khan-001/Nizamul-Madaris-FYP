import '../models/reference_dto.dart';

List<LocationReferenceDto> uniqueCityLocations(
  Iterable<LocationReferenceDto> locations,
) {
  return [];
}

LocationReferenceDto? locationById(
  Iterable<LocationReferenceDto> locations,
  String? id,
) {
  if (id == null) return null;
  for (final location in locations) {
    if (location.id == id) return location;
  }
  return null;
}
