// lib/features/news/data/models/article_model.dart

import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/article.dart';
import 'source_model.dart';

part 'article_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ArticleModel extends Article {
  const ArticleModel({
    required super.id,
    required super.title,
    required super.description,
    required super.content,
    required super.url,
    super.image,
    required super.publishedAt,
    required super.lang,
    required SourceModel super.source,
    super.isBookmarked,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    final sourceJson = json['source'];
    SourceModel source;
    if (sourceJson is Map<String, dynamic>) {
      source = SourceModel.fromJson(sourceJson);
    } else {
      source = const SourceModel(id: '', name: '', url: '');
    }

    // Generate a stable ID from url if id field is missing
    final id = json['id'] as String? ??
        json['url']?.toString().hashCode.abs().toString() ??
        '';

    return ArticleModel(
      id: id,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      content: json['content'] as String? ?? '',
      url: json['url'] as String? ?? '',
      image: json['image'] as String?,
      publishedAt: json['publishedAt'] as String? ?? '',
      lang: json['lang'] as String? ?? 'en',
      source: source,
    );
  }

  Map<String, dynamic> toJson() => _$ArticleModelToJson(this);

  factory ArticleModel.fromMap(Map<String, dynamic> map) {
    final source = SourceModel(
      id: map['sourceId'] as String? ?? '',
      name: map['sourceName'] as String? ?? '',
      url: map['sourceUrl'] as String? ?? '',
    );
    return ArticleModel(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      content: map['content'] as String? ?? '',
      url: map['url'] as String? ?? '',
      image: map['image'] as String?,
      publishedAt: map['publishedAt'] as String? ?? '',
      lang: map['lang'] as String? ?? 'en',
      source: source,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'content': content,
      'url': url,
      'image': image,
      'publishedAt': publishedAt,
      'lang': lang,
      'sourceId': source.id,
      'sourceName': source.name,
      'sourceUrl': source.url,
    };
  }

  factory ArticleModel.fromEntity(Article article) {
    return ArticleModel(
      id: article.id,
      title: article.title,
      description: article.description,
      content: article.content,
      url: article.url,
      image: article.image,
      publishedAt: article.publishedAt,
      lang: article.lang,
      source: SourceModel.fromEntity(article.source),
      isBookmarked: article.isBookmarked,
    );
  }
}
