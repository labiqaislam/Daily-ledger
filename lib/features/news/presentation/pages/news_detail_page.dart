// lib/features/news/presentation/pages/news_detail_page.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/article.dart';
import '../../../../core/utils/date_utils.dart';
import '../widgets/news_card.dart';

class NewsDetailPage extends ConsumerWidget {
  final Article article;

  const NewsDetailPage({super.key, required this.article});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F1A) : Colors.white,
      body: CustomScrollView(
        slivers: [
          // Hero App Bar
          SliverAppBar(
            expandedHeight: article.image != null ? 300 : 0,
            pinned: true,
            backgroundColor: isDark ? const Color(0xFF0F0F1A) : Colors.white,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor:
                    isDark ? Colors.black38 : Colors.white.withOpacity(0.9),
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                    size: 20,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor:
                      isDark ? Colors.black38 : Colors.white.withOpacity(0.9),
                  child: BookmarkButton(article: article),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                child: CircleAvatar(
                  backgroundColor:
                      isDark ? Colors.black38 : Colors.white.withOpacity(0.9),
                  child: IconButton(
                    icon: Icon(
                      Icons.share_rounded,
                      color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                      size: 20,
                    ),
                    onPressed: () => _shareArticle(context),
                  ),
                ),
              ),
            ],
            flexibleSpace:
                article.image != null && article.image!.isNotEmpty
                    ? FlexibleSpaceBar(
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: article.image!,
                            child: CachedNetworkImage(
                              imageUrl: article.image!,
                              fit: BoxFit.cover,
                              errorWidget:
                                  (_, __, ___) => Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors:
                                            isDark
                                                ? [
                                                  const Color(0xFF1E1E2E),
                                                  const Color(0xFF2D2D3D),
                                                ]
                                                : [
                                                  const Color(0xFFE8EAF6),
                                                  const Color(0xFFEEEEEE),
                                                ],
                                      ),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.newspaper_rounded,
                                        size: 64,
                                        color:
                                            isDark
                                                ? const Color(0xFF3949AB)
                                                : const Color(0xFF9FA8DA),
                                      ),
                                    ),
                                  ),
                            ),
                          ),
                          // Gradient overlay
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  (isDark
                                          ? const Color(0xFF0F0F1A)
                                          : Colors.white)
                                      .withOpacity(0.9),
                                ],
                                stops: const [0.5, 1.0],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    : null,
          ),

          // Article Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Source & Date Row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color:
                              isDark
                                  ? const Color(0xFF1A237E).withOpacity(0.3)
                                  : const Color(0xFFE8EAF6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          article.source.name,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color:
                                isDark
                                    ? const Color(0xFF9FA8DA)
                                    : const Color(0xFF1A237E),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.access_time_rounded,
                        size: 13,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        AppDateUtils.formatDate(article.publishedAt),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Title
                  Text(
                    article.title,
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                      letterSpacing: -0.5,
                    ),
                  ),

                  if (article.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:
                            isDark
                                ? const Color(0xFF1E1E2E)
                                : const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              isDark
                                  ? const Color(0xFF2D2D3D)
                                  : const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: Text(
                        article.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.italic,
                          color:
                              isDark
                                  ? const Color(0xFFD1D5DB)
                                  : const Color(0xFF374151),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                  _buildDivider(isDark),
                  const SizedBox(height: 20),

                  // Article Content
                  if (article.content.isNotEmpty)
                    _buildArticleContent(
                      context,
                      article.content,
                      theme,
                      isDark,
                    ),

                  const SizedBox(height: 32),

                  // Open in Browser Button
                  _OpenInBrowserButton(url: article.url),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            isDark ? const Color(0xFF2D2D3D) : const Color(0xFFE5E7EB),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildArticleContent(
    BuildContext context,
    String content,
    ThemeData theme,
    bool isDark,
  ) {
    // Clean up common API content artifacts
    final cleanContent =
        content.replaceAll(RegExp(r'\[\+\d+ chars\]'), '').trim();

    return Text(
      cleanContent,
      style: theme.textTheme.bodyLarge?.copyWith(
        height: 1.75,
        color: isDark ? const Color(0xFFD1D5DB) : const Color(0xFF1F2937),
      ),
    );
  }

  void _shareArticle(BuildContext context) {
    Share.share(
      '${article.title}\n\nRead more: ${article.url}',
      subject: article.title,
    );
  }
}

class _OpenInBrowserButton extends StatelessWidget {
  final String url;

  const _OpenInBrowserButton({required this.url});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => _launchUrl(context),
        icon: const Icon(Icons.open_in_browser_rounded),
        label: const Text('Read Full Article'),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF1A237E),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _launchUrl(BuildContext context) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open article in browser')),
        );
      }
    }
  }
}
