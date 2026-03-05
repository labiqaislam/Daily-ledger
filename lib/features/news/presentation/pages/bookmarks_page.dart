// lib/features/news/presentation/pages/bookmarks_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../providers/news_providers.dart';
import '../widgets/news_card.dart';
import '../widgets/error_widget.dart';
import '../../domain/entities/article.dart';
import 'news_detail_page.dart';

class BookmarksPage extends ConsumerStatefulWidget {
  const BookmarksPage({super.key});

  @override
  ConsumerState<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends ConsumerState<BookmarksPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bookmarksProvider.notifier).loadBookmarks();
    });
  }

  void _openArticle(Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NewsDetailPage(article: article),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookmarksState = ref.watch(bookmarksProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F0F1A) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Bookmarks'),
        backgroundColor:
            isDark ? const Color(0xFF0F0F1A) : Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (bookmarksState.articles.isNotEmpty)
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1A237E).withOpacity(0.3)
                      : const Color(0xFFE8EAF6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${bookmarksState.articles.length} saved',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? const Color(0xFF9FA8DA)
                        : const Color(0xFF1A237E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _buildBody(bookmarksState),
    );
  }

  Widget _buildBody(BookmarksState state) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1A237E)),
      );
    }

    if (state.error != null) {
      return NewsErrorWidget(
        message: state.error!,
        onRetry: () =>
            ref.read(bookmarksProvider.notifier).loadBookmarks(),
      );
    }

    if (state.articles.isEmpty) {
      return const EmptyStateWidget(
        title: 'No bookmarks yet',
        subtitle:
            'Save articles by tapping the bookmark icon. They\'ll appear here for offline reading.',
        icon: Icons.bookmark_border_rounded,
      );
    }

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: state.articles.length,
        itemBuilder: (context, index) {
          final article = state.articles[index];

          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: Dismissible(
                  key: Key(article.id),
                  direction: DismissDirection.endToStart,
                  background: _buildDismissBackground(),
                  onDismissed: (_) {
                    ref
                        .read(bookmarksProvider.notifier)
                        .toggleBookmark(article);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Bookmark removed'),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () {
                            ref
                                .read(bookmarksProvider.notifier)
                                .toggleBookmark(article.copyWith(
                                  isBookmarked: false,
                                ));
                          },
                        ),
                      ),
                    );
                  },
                  child: NewsCard(
                    article: article,
                    onTap: () => _openArticle(article),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
          const SizedBox(height: 4),
          Text(
            'Remove',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
