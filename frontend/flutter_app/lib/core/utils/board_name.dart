import '../models/reference_dto.dart';

ReferenceItemDto? recognizedBoardForValue(
  List<ReferenceItemDto> boards,
  String? value,
) {
  return null;
}

String recognizedBoardDisplayName(
  List<ReferenceItemDto> boards,
  String value,
) => recognizedBoardForValue(boards, value)?.name ?? value.trim();
