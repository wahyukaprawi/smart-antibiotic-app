import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import 'package:smart_antibiotic/models/antibiotic_detail_model.dart';
import 'package:smart_antibiotic/providers/antibiotic_provider.dart';
import 'package:smart_antibiotic/services/education_tts_service.dart';
import 'package:smart_antibiotic/utils/app_colors.dart';
import 'package:smart_antibiotic/utils/app_text.dart';
import 'package:smart_antibiotic/utils/custom_audio_player_bar.dart';
import 'package:smart_antibiotic/utils/custom_video_card.dart';
import 'package:smart_antibiotic/utils/custom_youtube_player_screen.dart';

class EducationAntibiotikDetailScreen extends StatefulWidget {
  final int categoryId;
  final int antibioticId;

  const EducationAntibiotikDetailScreen({
    super.key,
    required this.categoryId,
    required this.antibioticId,
  });

  @override
  State<EducationAntibiotikDetailScreen> createState() =>
      _EducationAntibiotikDetailScreenState();
}

class _EducationAntibiotikDetailScreenState
    extends State<EducationAntibiotikDetailScreen>
    with WidgetsBindingObserver {
  String selectedCategory = 'Ringkasan';
  bool _isLoading = true;

  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _sectionKeys = {};

  final EducationTtsService _audio = EducationTtsService.instance;
  int? _lastAudioSection;
  bool _languageWarningShown = false;

  final List<String> _tabs = [
    'Ringkasan',
    'Indikasi',
    'Mekanisme',
    'Dosis',
    'Video',
  ];

  static const List<String> _audioTabs = [
    'Ringkasan',
    'Indikasi',
    'Mekanisme',
    'Dosis',
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
    _audio.addListener(_onAudioChanged);

    for (final item in _tabs) {
      _sectionKeys[item] = GlobalKey();
    }

    _fetchData();
  }

  Future<void> _fetchData() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      await context.read<AntibioticProvider>().loadDetail(
        categoryId: widget.categoryId,
        antibioticId: widget.antibioticId,
      );
      if (mounted) {
        _prepareAudio(context.read<AntibioticProvider>().detail);
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _prepareAudio(AntibioticDetailModel? detail) {
    if (detail == null) {
      _audio.setSections([]);
      return;
    }

    final texts = {
      'Ringkasan': detail.summary,
      'Indikasi': detail.indication,
      'Mekanisme': detail.mechanism,
      'Dosis': detail.dosage,
    };

    _audio.setSections([
      for (final title in _audioTabs)
        EducationAudioSection(
          title: title,
          lines: _speakableLines(texts[title] ?? ''),
        ),
    ]);
  }

  static List<String> _speakableLines(String description) {
    return description
        .split('\n')
        .map((line) => line.trim().replaceFirst(RegExp(r'^•\s*'), ''))
        .where((line) => line.isNotEmpty)
        .toList();
  }

  void _onAudioChanged() {
    final index = _audio.sectionIndex;
    if (index != _lastAudioSection) {
      _lastAudioSection = index;
      if (index != null && mounted) {
        _onCategorySelected(_audioTabs[index]);
      }
    }

    if (_audio.isActive &&
        !_audio.languageAvailable &&
        !_languageWarningShown &&
        mounted) {
      _languageWarningShown = true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Suara Bahasa Indonesia belum terpasang di HP ini. '
            'Pasang lewat Pengaturan > Text-to-speech.',
          ),
        ),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _audio.pause();
    }
  }

  void _toggleListenAll() {
    if (_audio.isActive && _audio.isPlayAll) {
      _audio.stop();
    } else {
      _audio.playAll();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _audio.removeListener(_onAudioChanged);
    _audio.stop();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(String category) {
    final key = _sectionKeys[category];

    if (key != null && key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: 0.0,
      );
    }
  }

  void _onCategorySelected(String category) {
    setState(() {
      selectedCategory = category;
    });

    _scrollToSection(category);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AntibioticProvider>(
      builder: (context, provider, child) {
        final detail = provider.detail;
        final isLoading = _isLoading || provider.isLoadingDetail;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          child: Scaffold(
            body: ListenableBuilder(
              listenable: _audio,
              builder: (context, _) {
                final canListen =
                    !isLoading &&
                    detail != null &&
                    provider.detailError == null;

                return Column(
                  children: [
                    _buildHeader(
                      context,
                      title: detail?.name ?? '',
                      selectedCategory: selectedCategory,
                      onCategorySelected: _onCategorySelected,
                      isLoading: isLoading,
                      showListenButton: canListen,
                      isPlayingAll: _audio.isActive && _audio.isPlayAll,
                      onListenAll: _toggleListenAll,
                    ),

                    Expanded(
                      child: isLoading
                          ? _buildShimmerContent()
                          : provider.detailError != null
                          ? Center(child: Text(provider.detailError!))
                          : detail == null
                          ? const Center(child: Text('Data tidak ditemukan.'))
                          : Stack(
                              children: [
                                Positioned.fill(child: _buildContent(detail)),
                                if (_audio.isActive)
                                  Positioned(
                                    left: 12,
                                    right: 12,
                                    bottom: 8,
                                    child: CustomAudioPlayerBar(
                                      service: _audio,
                                      subtitle: detail.name,
                                    ),
                                  ),
                              ],
                            ),
                    ),

                    const SizedBox(height: 26),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(AntibioticDetailModel detail) {
    final List<Map<String, dynamic>> items = [
      {'title': 'Ringkasan', 'description': detail.summary},
      {'title': 'Indikasi', 'description': detail.indication},
      {'title': 'Mekanisme', 'description': detail.mechanism},
      {'title': 'Dosis', 'description': detail.dosage},
      {'title': 'Video', 'videoUrl': detail.videoUrl},
    ];

    return SingleChildScrollView(
      controller: _scrollController,
      padding: EdgeInsets.only(bottom: _audio.isActive ? 150 : 0),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];

          final String title = item['title'] as String;
          final String description = item['description']?.toString() ?? '';
          final String? videoUrl = item['videoUrl']?.toString();

          final bool isVideo = title == 'Video';

          final List<String> lines = description.split('\n');

          final int audioIndex = _audioTabs.indexOf(title);
          final bool isAudioSection =
              !isVideo && audioIndex >= 0 && description.trim().isNotEmpty;
          final bool isActive =
              isAudioSection && _audio.sectionIndex == audioIndex;
          final int highlightLine = isActive ? _audio.lineIndex : -1;
          int spokenLine = -1;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                key: _sectionKeys[title],
                padding: const EdgeInsets.only(top: 20),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  width: double.infinity,
                  color: isActive
                      ? AppColors.primaryDark
                      : AppColors.surfaceAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: isActive
                                ? AppColors.textWhite
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: isVideo
                    ? videoUrl != null && videoUrl.isNotEmpty
                          ? CustomVideoCard(
                              videoUrl: videoUrl,
                              title: detail.videoTitle,
                              duration: detail.videoDuration,
                              thumbnailUrl: detail.videoThumbnail,
                              onTap: () {
                                _audio.stop();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CustomYoutubePlayerScreen(
                                      videoUrl: videoUrl,
                                    ),
                                  ),
                                );
                              },
                            )
                          : Text(
                              'Video belum tersedia.',
                              style: AppTextStyles.bodyMedium,
                            )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: lines.map<Widget>((line) {
                          final trimmed = line.trim();

                          if (trimmed.isEmpty) {
                            return const SizedBox(height: 8);
                          }

                          spokenLine++;
                          final bool highlighted = spokenLine == highlightLine;

                          if (trimmed.startsWith('•')) {
                            final cleanText = trimmed.replaceFirst(
                              RegExp(r'^•\s*'),
                              '',
                            );

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: _buildHighlight(
                                highlighted,
                                _buildBulletItem(
                                  cleanText,
                                  highlighted: highlighted,
                                ),
                              ),
                            );
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: _buildHighlight(
                              highlighted,
                              Text(
                                line,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontSize: 18,
                                  fontWeight: highlighted
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ),

              const SizedBox(height: 4),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHighlight(bool highlighted, Widget child) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.surfaceAccent
            : AppColors.surfaceAccent.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }

  Widget _buildBulletItem(String text, {bool highlighted = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            '• ',
            style: AppTextStyles.bodyMedium.copyWith(fontSize: 18),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 18,
              height: 1.4,
              fontWeight: highlighted ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerContent() {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceSecondary,
      highlightColor: AppColors.surfaceCool,
      child: SingleChildScrollView(
        child: Column(
          children: List.generate(4, (index) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Container(
                    height: 36,
                    width: double.infinity,
                    color: AppColors.surfacePrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.surfacePrimary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.surfacePrimary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 220,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.surfacePrimary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            );
          }),
        ),
      ),
    );
  }
}

Widget _buildHeader(
  BuildContext context, {
  required String title,
  required String selectedCategory,
  required ValueChanged<String> onCategorySelected,
  required bool isLoading,
  required bool showListenButton,
  required bool isPlayingAll,
  required VoidCallback onListenAll,
}) {
  return Container(
    width: double.infinity,
    color: AppColors.primary,
    padding: const EdgeInsets.only(top: 12, bottom: 12),
    child: SafeArea(
      bottom: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                if (isLoading)
                  Shimmer.fromColors(
                    baseColor: AppColors.accent,
                    highlightColor: AppColors.primary,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                else
                  InkWell(
                    focusColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: AppColors.surfacePrimary,
                      ),
                    ),
                  ),

                const SizedBox(width: 14),

                if (isLoading)
                  Shimmer.fromColors(
                    baseColor: AppColors.accent,
                    highlightColor: AppColors.primary,
                    child: Container(
                      width: 150,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  )
                else
                  Expanded(child: _buildHeaderTitle(context, title)),

                if (showListenButton) ...[
                  const SizedBox(width: 12),
                  _buildListenAllButton(
                    isPlayingAll: isPlayingAll,
                    onTap: onListenAll,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (isLoading)
            Shimmer.fromColors(
              baseColor: AppColors.accent,
              highlightColor: AppColors.primary,
              child: SizedBox(
                height: 38,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: 5,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 80,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    );
                  },
                ),
              ),
            )
          else
            _buildTabBar(selectedCategory, onCategorySelected),
        ],
      ),
    ),
  );
}

Widget _buildHeaderTitle(BuildContext context, String title) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final baseStyle = AppTextStyles.titleLarge.copyWith(
        color: AppColors.textWhite,
      );

      final painter = TextPainter(
        text: TextSpan(text: title, style: baseStyle),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout(maxWidth: constraints.maxWidth);
      final fitsOneLine = !painter.didExceedMaxLines;
      painter.dispose();

      return Text(
        title,
        style: fitsOneLine
            ? baseStyle
            : baseStyle.copyWith(fontSize: 20, height: 1.2),
        maxLines: fitsOneLine ? 1 : 2,
        overflow: TextOverflow.ellipsis,
      );
    },
  );
}

Widget _buildListenAllButton({
  required bool isPlayingAll,
  required VoidCallback onTap,
}) {
  return Semantics(
    button: true,
    label: isPlayingAll ? 'Berhenti membacakan' : 'Dengarkan semua bagian',
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(left: 12, right: 14),
        decoration: BoxDecoration(
          color: AppColors.surfacePrimary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPlayingAll ? Icons.stop_rounded : Icons.headphones_rounded,
              size: 20,
              color: AppColors.primaryDark,
            ),
            const SizedBox(width: 6),
            Text(
              isPlayingAll ? 'Berhenti' : 'Dengarkan',
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primaryDark,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildTabBar(
  String selectedCategory,
  ValueChanged<String> onCategorySelected,
) {
  final items = ['Ringkasan', 'Indikasi', 'Mekanisme', 'Dosis', 'Video'];

  return SizedBox(
    height: 38,
    child: ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        final selected = selectedCategory == item;

        return InkWell(
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          onTap: () => onCategorySelected(item),
          child: Container(
            margin: EdgeInsets.only(right: index == items.length - 1 ? 0 : 12),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: selected ? AppColors.surfacePrimary : AppColors.accent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                item,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: selected ? AppColors.primary : AppColors.textWhite,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
