// lib/features/news/domain/entities/source.dart

import 'package:equatable/equatable.dart';

class Source extends Equatable {
  final String id;
  final String name;
  final String url;

  const Source({
    required this.id,
    required this.name,
    required this.url,
  });

  @override
  List<Object?> get props => [id, name, url];
}
