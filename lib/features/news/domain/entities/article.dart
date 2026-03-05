// lib/features/news/domain/entities/article.dart

import 'package:equatable/equatable.dart';
import 'source.dart';

class Article extends Equatable {
  final String id;
  final String title;
  final String description;
  final String content;
  final String url;
  final String? image;
  final String publishedAt;
  final String lang;
  final Source source;
  final bool isBookmarked;

  const Article({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.url,
    this.image,
    required this.publishedAt,
    required this.lang,
    required this.source,
    this.isBookmarked = false,
  });

  Article copyWith({
    String? id,
    String? title,
    String? description,
    String? content,
    String? url,
    String? image,
    String? publishedAt,
    String? lang,
    Source? source,
    bool? isBookmarked,
  }) {
    return Article(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      content: content ?? this.content,
      url: url ?? this.url,
      image: image ?? this.image,
      publishedAt: publishedAt ?? this.publishedAt,
      lang: lang ?? this.lang,
      source: source ?? this.source,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  @override
  List<Object?> get props => [id, title, url, publishedAt, isBookmarked];
}
