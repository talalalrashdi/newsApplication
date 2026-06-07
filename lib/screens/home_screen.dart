import 'package:flutter/material.dart';

import '../data/sample_articles.dart';
import '../models/news_article.dart';
import '../widgets/news_card.dart';
import '../widgets/page_title_block.dart';
import 'article_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  String _selectedCategory = 'الكل';
  final Set<String> _savedArticleIds = <String>{'2', '5'};

  List<NewsArticle> get _filteredArticles {
    if (_selectedCategory == 'الكل') {
      return SampleNewsData.articles;
    }

    return SampleNewsData.articles
        .where((NewsArticle article) => article.category == _selectedCategory)
        .toList();
  }

  List<NewsArticle> get _savedArticles {
    return SampleNewsData.articles
        .where((NewsArticle article) => _savedArticleIds.contains(article.id))
        .toList();
  }

  List<NewsArticle> get _popularArticles {
    final List<NewsArticle> articles = List<NewsArticle>.from(
      SampleNewsData.articles,
    );

    articles.sort((NewsArticle first, NewsArticle second) {
      if (first.isBreaking != second.isBreaking) {
        return first.isBreaking ? -1 : 1;
      }

      return first.readTime.compareTo(second.readTime);
    });

    return articles;
  }

  void _toggleSaved(NewsArticle article) {
    setState(() {
      if (_savedArticleIds.contains(article.id)) {
        _savedArticleIds.remove(article.id);
      } else {
        _savedArticleIds.add(article.id);
      }
    });
  }

  void _openArticle(NewsArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ArticleDetailsScreen(
          article: article,
          initiallySaved: _savedArticleIds.contains(article.id),
          onToggleSaved: () => _toggleSaved(article),
        ),
      ),
    );
  }

  Future<void> _showSettingsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return const _SettingsSheet(accountName: 'طلال');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    late final Widget currentBody;

    switch (_currentTab) {
      case 0:
        currentBody = _PopularTab(
          articles: _popularArticles,
          savedArticleIds: _savedArticleIds,
          onOpenArticle: _openArticle,
          onToggleSaved: _toggleSaved,
        );
        break;
      case 1:
        currentBody = _SavedTab(
          articles: _savedArticles,
          onOpenArticle: _openArticle,
          onToggleSaved: _toggleSaved,
        );
        break;
      case 2:
        currentBody = _NewsTab(
          selectedCategory: _selectedCategory,
          articles: _filteredArticles,
          onSelectCategory: (String category) {
            setState(() {
              _selectedCategory = category;
            });
          },
          onOpenArticle: _openArticle,
        );
        break;
      default:
        currentBody = _PopularTab(
          articles: _popularArticles,
          savedArticleIds: _savedArticleIds,
          onOpenArticle: _openArticle,
          onToggleSaved: _toggleSaved,
        );
        break;
    }

    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: currentBody,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (int index) {
          if (index == 3) {
            _showSettingsSheet();
            return;
          }

          setState(() {
            _currentTab = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bolt_rounded, size: 22),
            selectedIcon: Icon(Icons.bolt_rounded, size: 23),
            label: 'شائع',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded, size: 22),
            selectedIcon: Icon(Icons.bookmark_rounded, size: 23),
            label: 'علامة',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined, size: 22),
            selectedIcon: Icon(Icons.article_rounded, size: 23),
            label: 'الأخبار',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded, size: 22),
            selectedIcon: Icon(Icons.person_rounded, size: 23),
            label: 'الاعدادات',
          ),
        ],
      ),
    );
  }
}

class _NewsTab extends StatelessWidget {
  const _NewsTab({
    required this.selectedCategory,
    required this.articles,
    required this.onSelectCategory,
    required this.onOpenArticle,
  });

  final String selectedCategory;
  final List<NewsArticle> articles;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<NewsArticle> onOpenArticle;

  List<_NewsFilterPillData> get _filters => const <_NewsFilterPillData>[
        _NewsFilterPillData(label: 'الكل', value: 'الكل'),
        _NewsFilterPillData(label: 'اقتصادي', value: 'الأعمال'),
        _NewsFilterPillData(label: 'سياسي', value: 'العالم'),
        _NewsFilterPillData(label: 'رياضي', value: 'الرياضة'),
        _NewsFilterPillData(label: 'تقني', value: 'التقنية'),
      ];

  @override
  Widget build(BuildContext context) {
    final List<NewsArticle> visibleArticles =
        articles.isEmpty ? SampleNewsData.articles.take(2).toList() : articles;
    final List<NewsArticle> feedArticles = visibleArticles.take(2).toList();
    final int feedCount = feedArticles.length;

    return CustomScrollView(
      key: const ValueKey<String>('news-tab'),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        const CollapsiblePageHeader(
          title: 'الأخبار',
          subtitle:
              'آخر المستجدات والتحليلات عبر أبرز المصادر المحلية والعالمية.',
          horizontalPadding: 18,
        ),
        _PinnedNewsFiltersHeader(
          filters: _filters,
          selectedCategory: selectedCategory,
          onSelectCategory: onSelectCategory,
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: 12),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                final NewsArticle article = feedArticles[index];
                final bool isFirstItem = index == 0;

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == feedCount - 1 ? 0 : 14,
                  ),
                  child: _NewsFeedCard(
                    article: article,
                    sourceName: isFirstItem ? 'جريدة عمان' : 'قناة الجزيرة',
                    onTap: () => onOpenArticle(article),
                    artwork: isFirstItem
                        ? const _NewsEditorialArtwork()
                        : const _ConflictSceneArtwork(),
                    sourceAccentColor: isFirstItem
                        ? const Color(0xFF2B7DDE)
                        : const Color(0xFFDBA211),
                    sourceGlyph: isFirstItem ? 'عُمان' : 'الجزيرة',
                  ),
                );
              },
              childCount: feedArticles.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _PopularTab extends StatelessWidget {
  const _PopularTab({
    required this.articles,
    required this.savedArticleIds,
    required this.onOpenArticle,
    required this.onToggleSaved,
  });

  final List<NewsArticle> articles;
  final Set<String> savedArticleIds;
  final ValueChanged<NewsArticle> onOpenArticle;
  final ValueChanged<NewsArticle> onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final int visibleCount = articles.length < 3 ? articles.length : 3;

    return CustomScrollView(
      key: const ValueKey<String>('popular-tab'),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        const CollapsiblePageHeader(
          title: 'شائع خلال ٢٤ ساعة',
          subtitle:
              'أكثر الأخبار تداولًا واهتمامًا خلال اليوم في المنصات المختلفة.',
          horizontalPadding: 16,
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: 12),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                final NewsArticle article = articles[index];

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == visibleCount - 1 ? 0 : 14,
                  ),
                  child: _PopularStoryCard(
                    article: article,
                    badgeLabel: switch (index) {
                      0 => 'قائم في منصة X',
                      1 => 'قائم في الإنستغرام',
                      _ => 'قائم في الواتساب',
                    },
                    badgeColor: switch (index) {
                      0 => const Color(0xFFF5F5F5),
                      1 => const Color(0xFFFFF1EC),
                      _ => const Color(0xFFEFFBF2),
                    },
                    badgeIconColor: switch (index) {
                      1 => const Color(0xFFF35B53),
                      2 => const Color(0xFF1FAF5A),
                      _ => const Color(0xFF1E1E1E),
                    },
                    trailingIcon: switch (index) {
                      0 => Icons.close_rounded,
                      1 => Icons.camera_alt_outlined,
                      _ => Icons.chat_bubble_outline_rounded,
                    },
                    isSaved: savedArticleIds.contains(article.id),
                    onTap: () => onOpenArticle(article),
                    onToggleSaved: () => onToggleSaved(article),
                    visual: index == 1 ? const _OmanStoryArtwork() : null,
                  ),
                );
              },
              childCount: visibleCount,
            ),
          ),
        ),
      ],
    );
  }
}

class _NewsFilterPillData {
  const _NewsFilterPillData({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class _NewsFilterPill extends StatelessWidget {
  const _NewsFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isSelected = selected;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF2D89E7) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF2D89E7)
                  : const Color(0xFFD8E0EB),
            ),
            boxShadow: isSelected
                ? const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x1A2D89E7),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.15,
                color: isSelected ? Colors.white : const Color(0xFF1D1D1F),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinnedNewsFiltersHeader extends StatelessWidget {
  const _PinnedNewsFiltersHeader({
    required this.filters,
    required this.selectedCategory,
    required this.onSelectCategory,
  });

  final List<_NewsFilterPillData> filters;
  final String selectedCategory;
  final ValueChanged<String> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      toolbarHeight: 54,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters
                .map(
                  (_NewsFilterPillData filter) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _NewsFilterPill(
                      label: filter.label,
                      selected: selectedCategory == filter.value,
                      onTap: () => onSelectCategory(filter.value),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _NewsFeedCard extends StatelessWidget {
  const _NewsFeedCard({
    required this.article,
    required this.sourceName,
    required this.onTap,
    required this.artwork,
    required this.sourceAccentColor,
    required this.sourceGlyph,
  });

  final NewsArticle article;
  final String sourceName;
  final VoidCallback onTap;
  final Widget artwork;
  final Color sourceAccentColor;
  final String sourceGlyph;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE7E3DA)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    children: [
                      Text(
                        article.publishedDateTimeLabel,
                        style: const TextStyle(
                          color: Color(0xFFB5B0A8),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      _NewsSourceBrand(
                        sourceName: sourceName,
                        sourceGlyph: sourceGlyph,
                        sourceAccentColor: sourceAccentColor,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                artwork,
                const SizedBox(height: 12),
                Text(
                  article.summary,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 16,
                        height: 1.75,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF202124),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NewsSourceBrand extends StatelessWidget {
  const _NewsSourceBrand({
    required this.sourceName,
    required this.sourceGlyph,
    required this.sourceAccentColor,
  });

  final String sourceName;
  final String sourceGlyph;
  final Color sourceAccentColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          sourceName,
          style: TextStyle(
            color: sourceAccentColor,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: sourceAccentColor.withOpacity(0.09),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            sourceGlyph,
            style: TextStyle(
              color: sourceAccentColor,
              fontSize: sourceGlyph == 'عُمان' ? 9 : 9.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _SavedTab extends StatelessWidget {
  const _SavedTab({
    required this.articles,
    required this.onOpenArticle,
    required this.onToggleSaved,
  });

  final List<NewsArticle> articles;
  final ValueChanged<NewsArticle> onOpenArticle;
  final ValueChanged<NewsArticle> onToggleSaved;

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) {
      return CustomScrollView(
        key: const ValueKey<String>('saved-tab-empty'),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          const CollapsiblePageHeader(
            title: 'علامة',
            subtitle: 'الاخبار التي قمت بوضع علامه لها',
            horizontalPadding: 20,
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.bookmark_border_rounded,
                        size: 34,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'لا توجد أخبار محفوظة',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'احفظ الأخبار المهمة لتعود إليها بسرعة من هذا التبويب.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return CustomScrollView(
      key: const ValueKey<String>('saved-tab-list'),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        const CollapsiblePageHeader(
          title: 'علامة',
          subtitle: 'الاخبار التي قمت بوضع علامه لها',
          horizontalPadding: 20,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                final NewsArticle article = articles[index];

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == articles.length - 1 ? 0 : 14,
                  ),
                  child: NewsCard(
                    article: article,
                    isSaved: true,
                    onTap: () => onOpenArticle(article),
                    onToggleSaved: () => onToggleSaved(article),
                  ),
                );
              },
              childCount: articles.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _PopularStoryCard extends StatelessWidget {
  const _PopularStoryCard({
    required this.article,
    required this.badgeLabel,
    required this.badgeColor,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSaved,
    this.visual,
    this.trailingIcon = Icons.link_rounded,
    this.badgeIconColor = const Color(0xFF1E1E1E),
  });

  final NewsArticle article;
  final String badgeLabel;
  final Color badgeColor;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;
  final Widget? visual;
  final IconData trailingIcon;
  final Color badgeIconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFE9E4DB),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _StorySourceBadge(
                    label: badgeLabel,
                    backgroundColor: badgeColor,
                    iconColor: badgeIconColor,
                    icon: trailingIcon,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  article.title,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 17,
                        height: 1.7,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.2,
                      ),
                ),
                if (visual != null) ...[
                  const SizedBox(height: 16),
                  visual!,
                ],
                const SizedBox(height: 16),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    children: [
                      Text(
                        article.publishedDateTimeLabel,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFFB0ACA4),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      const Spacer(),
                      _StoryIconButton(
                        icon: isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        onTap: onToggleSaved,
                        semanticLabel: 'وضع علامة',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StorySourceBadge extends StatelessWidget {
  const _StorySourceBadge({
    required this.label,
    required this.backgroundColor,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final Color backgroundColor;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryIconButton extends StatelessWidget {
  const _StoryIconButton({
    required this.icon,
    this.onTap,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 23,
            color: const Color(0xFF1E1E1E),
          ),
        ),
      ),
    );
  }
}

class _NewsEditorialArtwork extends StatelessWidget {
  const _NewsEditorialArtwork();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 172,
        width: double.infinity,
        child: CustomPaint(
          painter: _NewsEditorialPainter(),
        ),
      ),
    );
  }
}

class _ConflictSceneArtwork extends StatelessWidget {
  const _ConflictSceneArtwork();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 172,
        width: double.infinity,
        child: CustomPaint(
          painter: _ConflictScenePainter(),
        ),
      ),
    );
  }
}

class _OmanStoryArtwork extends StatelessWidget {
  const _OmanStoryArtwork();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 300,
        width: double.infinity,
        child: CustomPaint(
          painter: _OmanStoryPainter(),
        ),
      ),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({
    required this.accountName,
  });

  final String accountName;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 290,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9D6D1),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const Spacer(),
              Text(
                accountName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF111111),
                    ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF111111),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'تسجيل الخروج',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewsEditorialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint bg = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFD8EEF8),
          Color(0xFFA9D7F3),
          Color(0xFFDCEFF7),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    final Paint glassPanel = Paint()..color = const Color(0xFFBDE3F7);
    for (int i = 0; i < 6; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * (size.width / 6), 0, 6, size.height),
        Paint()..color = Colors.white.withOpacity(0.45),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.52, 0, size.width * 0.48, size.height),
      Paint()..color = const Color(0xFFBDE3F7).withOpacity(0.35),
    );

    final Paint floor = Paint()..color = const Color(0xFFD6D0C9);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.28),
      floor,
    );

    _drawPerson(
      canvas,
      center: Offset(size.width * 0.18, size.height * 0.56),
      robeColor: const Color(0xFFEAE8E4),
      headColor: const Color(0xFFD0A07A),
      scale: 1.05,
      hasRedHat: false,
    );
    _drawPerson(
      canvas,
      center: Offset(size.width * 0.39, size.height * 0.52),
      robeColor: const Color(0xFFF6F4EF),
      headColor: const Color(0xFFCC9A73),
      scale: 1.18,
      hasRedHat: false,
    );
    _drawPerson(
      canvas,
      center: Offset(size.width * 0.57, size.height * 0.58),
      robeColor: const Color(0xFFEFDDD1),
      headColor: const Color(0xFFC58D69),
      scale: 0.96,
      hasRedHat: false,
      facingLeft: true,
    );
    _drawPerson(
      canvas,
      center: Offset(size.width * 0.74, size.height * 0.59),
      robeColor: const Color(0xFFB78445),
      headColor: const Color(0xFF9B6C49),
      scale: 0.93,
      hasRedHat: true,
    );

    final Paint foregroundRobe = Paint()..color = const Color(0xFF433956);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.28, size.height * 0.94),
          width: size.width * 0.25,
          height: size.height * 0.6,
        ),
        const Radius.circular(28),
      ),
      foregroundRobe,
    );
    canvas.drawCircle(
      Offset(size.width * 0.28, size.height * 0.62),
      18,
      Paint()..color = const Color(0xFF674C67),
    );
  }

  void _drawPerson(
    Canvas canvas, {
    required Offset center,
    required Color robeColor,
    required Color headColor,
    required double scale,
    bool hasRedHat = false,
    bool facingLeft = false,
  }) {
    final Paint robe = Paint()..color = robeColor;
    final Paint head = Paint()..color = headColor;

    canvas.drawCircle(center.translate(0, -40 * scale), 11 * scale, head);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: 34 * scale,
          height: 82 * scale,
        ),
        Radius.circular(18 * scale),
      ),
      robe,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: center.translate(facingLeft ? -12 * scale : 12 * scale, -4),
        width: 10 * scale,
        height: 38 * scale,
      ),
      robe,
    );
    if (hasRedHat) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center.translate(0, -52 * scale),
            width: 22 * scale,
            height: 12 * scale,
          ),
          Radius.circular(6 * scale),
        ),
        Paint()..color = const Color(0xFFAB2033),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ConflictScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint sky = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF8C8C8C),
          Color(0xFFC5C5C5),
          Color(0xFFE6E6E6),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);
    canvas.drawRect(rect, sky);

    final Paint dust = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFDAD7D2),
          Color(0xFF8C857D),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(
        Rect.fromLTWH(0, size.height * 0.4, size.width, size.height * 0.6),
      );

    final Path road = Path()
      ..moveTo(size.width * 0.16, size.height)
      ..lineTo(size.width * 0.42, size.height * 0.52)
      ..lineTo(size.width * 0.62, size.height * 0.52)
      ..lineTo(size.width * 0.84, size.height)
      ..close();
    canvas.drawPath(road, dust);

    final Paint rubble = Paint()..color = const Color(0xFF69645F);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height)
        ..lineTo(0, size.height * 0.35)
        ..lineTo(size.width * 0.28, size.height * 0.55)
        ..lineTo(size.width * 0.24, size.height)
        ..close(),
      rubble,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width, size.height)
        ..lineTo(size.width, size.height * 0.28)
        ..lineTo(size.width * 0.72, size.height * 0.58)
        ..lineTo(size.width * 0.78, size.height)
        ..close(),
      Paint()..color = const Color(0xFF7A746F),
    );

    final Paint vehicle = Paint()..color = const Color(0xFF646565);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.05,
          size.height * 0.58,
          size.width * 0.32,
          size.height * 0.2,
        ),
        const Radius.circular(10),
      ),
      vehicle,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.1,
        size.height * 0.48,
        size.width * 0.2,
        size.height * 0.14,
      ),
      Paint()..color = const Color(0xFF808486),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.12,
        size.height * 0.5,
        size.width * 0.07,
        size.height * 0.07,
      ),
      Paint()..color = const Color(0xFFB7B7B7),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.205,
        size.height * 0.5,
        size.width * 0.07,
        size.height * 0.07,
      ),
      Paint()..color = const Color(0xFFB7B7B7),
    );
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.8),
      13,
      Paint()..color = const Color(0xFF2F2F2F),
    );
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.8),
      13,
      Paint()..color = const Color(0xFF2F2F2F),
    );

    _drawSoldier(canvas, Offset(size.width * 0.04, size.height * 0.74), 0.9);
    _drawSoldier(canvas, Offset(size.width * 0.38, size.height * 0.7), 1.0);

    final Paint fog = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.05),
          Colors.white.withOpacity(0.34),
          Colors.transparent,
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);
    canvas.drawRect(rect, fog);
  }

  void _drawSoldier(Canvas canvas, Offset base, double scale) {
    final Paint uniform = Paint()..color = const Color(0xFF3A3A3A);
    canvas.drawCircle(base.translate(0, -22 * scale), 6 * scale, uniform);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: base,
          width: 12 * scale,
          height: 32 * scale,
        ),
        Radius.circular(4 * scale),
      ),
      uniform,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: base.translate(8 * scale, -5 * scale),
        width: 14 * scale,
        height: 3 * scale,
      ),
      Paint()..color = const Color(0xFF262626),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OmanStoryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint sky = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF6EDBF0),
          Color(0xFFBDF7F4),
          Color(0xFFFFF0B6),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);

    canvas.drawRect(rect, sky);

    final Paint confetti = Paint()..style = PaintingStyle.fill;
    final List<Color> colors = <Color>[
      const Color(0xFFEB4335),
      const Color(0xFFFFFFFF),
      const Color(0xFF16A34A),
    ];

    for (int i = 0; i < 80; i++) {
      final double dx = (i * 17.0) % size.width;
      final double dy = (i * 31.0) % (size.height * 0.55);
      confetti.color = colors[i % colors.length];
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate((i % 7) * 0.18);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 22, height: 4),
          const Radius.circular(12),
        ),
        confetti,
      );
      canvas.restore();
    }

    final Paint building = Paint()..color = const Color(0xFFD9A65E);
    final Rect gate = Rect.fromLTWH(
      size.width * 0.37,
      size.height * 0.33,
      size.width * 0.26,
      size.height * 0.5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(gate, const Radius.circular(18)),
      building,
    );

    final Paint archShadow = Paint()..color = const Color(0xFF804B2A);
    final Path arch = Path()
      ..moveTo(size.width * 0.5, size.height * 0.42)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.25,
        size.width * 0.42,
        size.height * 0.56,
      )
      ..lineTo(size.width * 0.42, size.height * 0.82)
      ..lineTo(size.width * 0.58, size.height * 0.82)
      ..lineTo(size.width * 0.58, size.height * 0.56)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.25,
        size.width * 0.5,
        size.height * 0.42,
      );
    canvas.drawPath(arch, archShadow);

    final Paint dome = Paint()..color = const Color(0xFFC78747);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.28),
        width: size.width * 0.18,
        height: size.height * 0.18,
      ),
      dome,
    );

    final Paint flagPole = Paint()
      ..color = const Color(0xFF5B4634)
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(size.width * 0.32, size.height * 0.1),
      Offset(size.width * 0.32, size.height * 0.4),
      flagPole,
    );

    final Path flag = Path()
      ..moveTo(size.width * 0.32, size.height * 0.12)
      ..quadraticBezierTo(
        size.width * 0.47,
        size.height * 0.06,
        size.width * 0.7,
        size.height * 0.15,
      )
      ..lineTo(size.width * 0.7, size.height * 0.28)
      ..quadraticBezierTo(
        size.width * 0.47,
        size.height * 0.2,
        size.width * 0.32,
        size.height * 0.27,
      )
      ..close();

    final Paint redPaint = Paint()..color = const Color(0xFFD61F26);
    final Paint whitePaint = Paint()..color = Colors.white;
    final Paint greenPaint = Paint()..color = const Color(0xFF16A34A);

    canvas.save();
    canvas.clipPath(flag);
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.32, size.height * 0.11, size.width * 0.4,
          size.height * 0.06),
      redPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.32, size.height * 0.17, size.width * 0.4,
          size.height * 0.055),
      whitePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.32, size.height * 0.225, size.width * 0.4,
          size.height * 0.06),
      greenPaint,
    );
    canvas.restore();

    final Paint sideBuildings = Paint()..color = const Color(0xFFE7BE74);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
            0, size.height * 0.3, size.width * 0.22, size.height * 0.55),
        const Radius.circular(24),
      ),
      sideBuildings,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.78, size.height * 0.34, size.width * 0.22,
            size.height * 0.5),
        const Radius.circular(24),
      ),
      sideBuildings,
    );

    final Paint crowd = Paint()..color = const Color(0xFF8C5A34);
    for (int i = 0; i < 18; i++) {
      final double dx = 18 + (i * (size.width - 36) / 17);
      final double height = 44 + (i % 3) * 10;
      canvas.drawCircle(
        Offset(dx, size.height - 58 - (i % 2) * 10),
        10,
        crowd,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(dx, size.height - 30),
            width: 18,
            height: height.toDouble(),
          ),
          const Radius.circular(9),
        ),
        Paint()
          ..color =
              i.isEven ? const Color(0xFFA9D7D6) : const Color(0xFFDBE9F4),
      );
    }

    final Paint flowers = Paint()..color = const Color(0xFFED4B6E);
    for (int i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(10 + i * 18, size.height - 10 - (i % 2) * 8),
        7,
        flowers,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
