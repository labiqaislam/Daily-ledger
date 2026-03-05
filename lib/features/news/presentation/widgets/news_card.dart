// lib/features/news/presentation/widgets/news_card.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../domain/entities/article.dart';
import '../../../../core/utils/date_utils.dart';
import '../providers/news_providers.dart';

class NewsCard extends ConsumerWidget {
  final Article article;
  final VoidCallback onTap;
  final bool animate;

  const NewsCard({
    super.key,
    required this.article,
    required this.onTap,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.3)
                  : Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Image
              if (article.image != null && article.image!.isNotEmpty)
                _ArticleImage(imageUrl: article.image!),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Source Chip
                    _SourceChip(
                      sourceName: article.source.name,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),

                    // Title
                    Text(
                      article.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),

                    if (article.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        article.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Footer
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 13,
                                color: theme.textTheme.bodySmall?.color,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                AppDateUtils.timeAgo(article.publishedAt),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        _BookmarkButton(article: article),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleImage extends StatelessWidget {
  final String imageUrl;

  const _ArticleImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Hero(
      tag: imageUrl,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) => Shimmer.fromColors(
          baseColor:
              isDark ? const Color(0xFF2D2D3D) : const Color(0xFFE5E7EB),
          highlightColor:
              isDark ? const Color(0xFF3D3D4D) : const Color(0xFFF3F4F6),
          child: Container(
            height: 200,
            color: Colors.white,
          ),
        ),
        errorWidget: (context, url, error) => Container(
          height: 180,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF1E1E2E), const Color(0xFF2D2D3D)]
                  : [const Color(0xFFE8EAF6), const Color(0xFFEEEEEE)],
            ),
          ),
          child: Center(
            child: Icon(
              Icons.newspaper_rounded,
              size: 48,
              color: isDark
                  ? const Color(0xFF3949AB)
                  : const Color(0xFF9FA8DA),
            ),
          ),
        ),
      ),
    );
  }
}

class _SourceChip extends StatelessWidget {
  final String sourceName;
  final bool isDark;

  const _SourceChip({required this.sourceName, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (sourceName.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1A237E).withOpacity(0.3)
            : const Color(0xFFE8EAF6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        sourceName,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: isDark
                  ? const Color(0xFF9FA8DA)
                  : const Color(0xFF1A237E),
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _BookmarkButton extends ConsumerWidget {
  final Article article;

  const _BookmarkButton({required this.article});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        final bookmarksNotifier = ref.read(bookmarksProvider.notifier);
        final wasBookmarked = article.isBookmarked;
        await bookmarksNotifier.toggleBookmark(article);

        ref.read(newsProvider.notifier).updateArticleBookmark(
              article.id,
              !wasBookmarked,
            );

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                wasBookmarked ? 'Removed from bookmarks' : 'Added to bookmarks',
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Icon(
          article.isBookmarked
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          key: ValueKey(article.isBookmarked),
          color: article.isBookmarked
              ? const Color(0xFF1A237E)
              : Theme.of(context).textTheme.bodySmall?.color,
          size: 22,
        ),
      ),
    );
  }
}

class BookmarkButton extends ConsumerWidget {
  final Article article;
  final double size;

  const BookmarkButton({
    super.key,
    required this.article,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      onPressed: () async {
        final bookmarksNotifier = ref.read(bookmarksProvider.notifier);
        final wasBookmarked = article.isBookmarked;
        await bookmarksNotifier.toggleBookmark(article);

        ref.read(newsProvider.notifier).updateArticleBookmark(
              article.id,
              !wasBookmarked,
            );

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                wasBookmarked ? 'Removed from bookmarks' : 'Saved to bookmarks',
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Icon(
          article.isBookmarked
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          key: ValueKey(article.isBookmarked),
          color: article.isBookmarked
              ? const Color(0xFF1A237E)
              : null,
          size: size,
        ),
      ),
      tooltip: article.isBookmarked ? 'Remove bookmark' : 'Save article',
    );
  }
}
