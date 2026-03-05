// lib/features/news/presentation/providers/news_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/article.dart';
import '../../domain/usecases/get_news.dart';
import '../../domain/usecases/get_cached_news.dart';
import '../../domain/usecases/bookmark_article.dart';

// ── State Classes ──────────────────────────────────────────────────────────────

class NewsState {
  final List<Article> articles;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isOffline;
  final String? error;
  final int currentPage;
  final bool hasMore;

  const NewsState({
    this.articles = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isOffline = false,
    this.error,
    this.currentPage = 1,
    this.hasMore = true,
  });

  NewsState copyWith({
    List<Article>? articles,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isOffline,
    String? error,
    int? currentPage,
    bool? hasMore,
  }) {
    return NewsState(
      articles: articles ?? this.articles,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isOffline: isOffline ?? this.isOffline,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class BookmarksState {
  final List<Article> articles;
  final bool isLoading;
  final String? error;

  const BookmarksState({
    this.articles = const [],
    this.isLoading = false,
    this.error,
  });

  BookmarksState copyWith({
    List<Article>? articles,
    bool? isLoading,
    String? error,
  }) {
    return BookmarksState(
      articles: articles ?? this.articles,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// ── News Notifier ──────────────────────────────────────────────────────────────

class NewsNotifier extends StateNotifier<NewsState> {
  final GetNews _getNews;
  final GetCachedNews _getCachedNews;

  NewsNotifier({
    required GetNews getNews,
    required GetCachedNews getCachedNews,
  })  : _getNews = getNews,
        _getCachedNews = getCachedNews,
        super(const NewsState());

  Future<void> fetchNews({bool refresh = false}) async {
    if (refresh || state.articles.isEmpty) {
      state = state.copyWith(isLoading: true, error: null);

      final result = await _getNews(page: 1, pageSize: 10);
      result.fold(
        (failure) {
          // If fetch fails, try to load cached
          _loadCachedAsOffline(failure.message);
        },
        (articles) {
          state = state.copyWith(
            articles: articles,
            isLoading: false,
            isOffline: false,
            currentPage: 1,
            hasMore: articles.length >= 10,
          );
        },
      );
    }
  }

  Future<void> _loadCachedAsOffline(String errorMessage) async {
    final cachedResult = await _getCachedNews();
    cachedResult.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: errorMessage,
          isOffline: true,
        );
      },
      (cachedArticles) {
        state = state.copyWith(
          articles: cachedArticles,
          isLoading: false,
          isOffline: true,
          hasMore: false,
        );
      },
    );
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.isOffline) return;

    state = state.copyWith(isLoadingMore: true);
    final nextPage = state.currentPage + 1;

    final result = await _getNews(page: nextPage, pageSize: 10);
    result.fold(
      (failure) {
        state = state.copyWith(isLoadingMore: false);
      },
      (newArticles) {
        state = state.copyWith(
          articles: [...state.articles, ...newArticles],
          isLoadingMore: false,
          currentPage: nextPage,
          hasMore: newArticles.length >= 10,
        );
      },
    );
  }

  void updateArticleBookmark(String articleId, bool isBookmarked) {
    final updatedArticles = state.articles.map((article) {
      if (article.id == articleId) {
        return article.copyWith(isBookmarked: isBookmarked);
      }
      return article;
    }).toList();

    state = state.copyWith(articles: updatedArticles);
  }
}

// ── Bookmarks Notifier ─────────────────────────────────────────────────────────

class BookmarksNotifier extends StateNotifier<BookmarksState> {
  final GetBookmarkedArticles _getBookmarks;
  final BookmarkArticle _bookmarkArticle;
  final RemoveBookmark _removeBookmark;

  BookmarksNotifier({
    required GetBookmarkedArticles getBookmarks,
    required BookmarkArticle bookmarkArticle,
    required RemoveBookmark removeBookmark,
  })  : _getBookmarks = getBookmarks,
        _bookmarkArticle = bookmarkArticle,
        _removeBookmark = removeBookmark,
        super(const BookmarksState());

  Future<void> loadBookmarks() async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _getBookmarks();
    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (articles) {
        state = state.copyWith(articles: articles, isLoading: false);
      },
    );
  }

  Future<bool> toggleBookmark(Article article) async {
    if (article.isBookmarked) {
      final result = await _removeBookmark(article.id);
      return result.fold((_) => false, (_) {
        final updated = state.articles
            .where((a) => a.id != article.id)
            .toList();
        state = state.copyWith(articles: updated);
        return true;
      });
    } else {
      final result = await _bookmarkArticle(article.copyWith(isBookmarked: true));
      return result.fold((_) => false, (_) {
        state = state.copyWith(
          articles: [article.copyWith(isBookmarked: true), ...state.articles],
        );
        return true;
      });
    }
  }
}

// ── Search Notifier ────────────────────────────────────────────────────────────

class SearchNotifier extends StateNotifier<AsyncValue<List<Article>>> {
  final SearchArticles _searchArticles;

  SearchNotifier({required SearchArticles searchArticles})
      : _searchArticles = searchArticles,
        super(const AsyncValue.data([]));

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();
    final result = await _searchArticles(query.trim());
    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (articles) => state = AsyncValue.data(articles),
    );
  }

  void clear() {
    state = const AsyncValue.data([]);
  }
}

// ── Providers ─────────────────────────────────────────────────────────────────

final newsProvider = StateNotifierProvider<NewsNotifier, NewsState>((ref) {
  return NewsNotifier(
    getNews: sl<GetNews>(),
    getCachedNews: sl<GetCachedNews>(),
  );
});

final bookmarksProvider =
    StateNotifierProvider<BookmarksNotifier, BookmarksState>((ref) {
  return BookmarksNotifier(
    getBookmarks: sl<GetBookmarkedArticles>(),
    bookmarkArticle: sl<BookmarkArticle>(),
    removeBookmark: sl<RemoveBookmark>(),
  );
});

final searchProvider =
    StateNotifierProvider<SearchNotifier, AsyncValue<List<Article>>>((ref) {
  return SearchNotifier(searchArticles: sl<SearchArticles>());
});

final darkModeProvider = StateProvider<bool>((ref) => false);
