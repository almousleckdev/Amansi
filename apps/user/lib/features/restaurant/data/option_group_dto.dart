import '../../../core/json/json_list_reader.dart';
import 'option_dto.dart';

class OptionGroupDto {
  const OptionGroupDto({
    required this.id,
    required this.name,
    required this.required,
    required this.minSelections,
    required this.maxSelections,
    required this.options,
  });

  factory OptionGroupDto.fromJson(Map<String, dynamic> json) => OptionGroupDto(
    id: json['id'] as String,
    name: json['name'] as String,
    required: json['required'] as bool,
    minSelections: json['minSelections'] as int,
    maxSelections: json['maxSelections'] as int,
    options: readObjectList(json['options'], OptionDto.fromJson),
  );

  final String id;
  final String name;
  final bool required;
  final int minSelections;
  final int maxSelections;
  final List<OptionDto> options;

  bool get isSingleChoice => maxSelections == 1;
}
