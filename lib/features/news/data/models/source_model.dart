// lib/features/news/data/models/source_model.dart

import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/source.dart';

part 'source_model.g.dart';

@JsonSerializable()
class SourceModel extends Source {
  const SourceModel({
    required super.id,
    required super.name,
    required super.url,
  });

  factory SourceModel.fromJson(Map<String, dynamic> json) =>
      _$SourceModelFromJson(json);

  Map<String, dynamic> toJson() => _$SourceModelToJson(this);

  factory SourceModel.fromEntity(Source source) {
    return SourceModel(
      id: source.id,
      name: source.name,
      url: source.url,
    );
  }

  factory SourceModel.fromMap(Map<String, dynamic> map) {
    return SourceModel(
      id: map['sourceId'] as String? ?? '',
      name: map['sourceName'] as String? ?? '',
      url: map['sourceUrl'] as String? ?? '',
    );
  }
}
