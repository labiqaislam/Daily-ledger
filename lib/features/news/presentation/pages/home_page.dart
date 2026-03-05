// lib/features/news/presentation/pages/home_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../providers/news_providers.dart';
import '../widgets/news_card.dart';
import '../widgets/shimmer_loader.dart';
import '../widgets/offline_banner.dart';
import '../widgets/error_widget.dart';
import '../../domain/entities/article.dart';
import 'news_detail_page.dart';
import 'bookmarks_page.dart';
import 'search_page.dart';
import 'notification_settings_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with AutomaticKeepAliveClientMixin {
  final _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(newsProvider.notifier).fetchNews();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(newsProvider.notifier).loadMore();
    }
  }

  Future<void> _onRefresh() async {
    await ref.read(newsProvider.notifier).fetchNews(refresh: true);
  }

  void _openArticle(Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NewsDetailPage(article: article)),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final newsState = ref.watch(newsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F0F1A) : const Color(0xFFF8F9FA),
      body: NestedScrollView(
        headerSliverBuilder:
            (context, innerBoxIsScrolled) => [
              SliverAppBar(
                floating: true,
                snap: true,
                pinned: false,
                backgroundColor:
                    isDark ? const Color(0xFF0F0F1A) : Colors.white,
                surfaceTintColor: Colors.transparent,
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.newspaper_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Daily Ledger',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SearchPage()),
                      );
                    },
                    icon: const Icon(Icons.search_rounded),
                    tooltip: 'Search',
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BookmarksPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.bookmark_border_rounded),
                    tooltip: 'Bookmarks',
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationSettingsPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.notifications_none_rounded),
                    tooltip: 'Notification Settings',
                  ),
                  const SizedBox(width: 4),
                ],
                bottom:
                    newsState.isOffline
                        ? const PreferredSize(
                          preferredSize: Size.fromHeight(34),
                          child: OfflineBanner(),
                        )
                        : null,
              ),
            ],
        body: _buildBody(newsState),
      ),
    );
  }

  Widget _buildBody(NewsState newsState) {
    if (newsState.isLoading) {
      return const ShimmerLoader();
    }

    if (newsState.error != null && newsState.articles.isEmpty) {
      return NewsErrorWidget(
        message: newsState.error!,
        onRetry: () => ref.read(newsProvider.notifier).fetchNews(refresh: true),
      );
    }

    if (newsState.articles.isEmpty) {
      return EmptyStateWidget(
        title: 'No news yet',
        subtitle: 'Pull down to refresh and load the latest headlines',
        icon: Icons.newspaper_rounded,
        onAction:
            () => ref.read(newsProvider.notifier).fetchNews(refresh: true),
        actionLabel: 'Refresh',
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: const Color(0xFF1A237E),
      child: AnimationLimiter(
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount:
              newsState.articles.length + (newsState.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == newsState.articles.length) {
              return const _LoadMoreIndicator();
            }

            final article = newsState.articles[index];

            return AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 375),
              child: SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(
                  child: NewsCard(
                    article: article,
                    onTap: () => _openArticle(article),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Color(0xFF1A237E),
          ),
        ),
      ),
    );
  }
}
