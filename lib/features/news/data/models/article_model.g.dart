// lib/features/news/data/models/article_model.g.dart
// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unused_element

part of 'article_model.dart';

ArticleModel _$ArticleModelFromJson(Map<String, dynamic> json) => ArticleModel(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  content: json['content'] as String,
  url: json['url'] as String,
  image: json['image'] as String?,
  publishedAt: json['publishedAt'] as String,
  lang: json['lang'] as String,
  source: SourceModel.fromJson(json['source'] as Map<String, dynamic>),
  isBookmarked: json['isBookmarked'] as bool? ?? false,
);

Map<String, dynamic> _$ArticleModelToJson(ArticleModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'content': instance.content,
      'url': instance.url,
      'image': instance.image,
      'publishedAt': instance.publishedAt,
      'lang': instance.lang,
      'source': (instance.source as SourceModel).toJson(),
      'isBookmarked': instance.isBookmarked,
    };
