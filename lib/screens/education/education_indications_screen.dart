import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smart_antibiotic/services/education_tts_service.dart';
import 'package:smart_antibiotic/utils/education_audio_page.dart';

import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/custom_list_card.dart';

class EducationIndicationsScreen extends StatefulWidget {
  const EducationIndicationsScreen({super.key});

  @override
  State<EducationIndicationsScreen> createState() =>
      _EducationIndicationsScreenState();
}

const String _intro =
    'Menurut WHO (2025) beberapa penyakit yang disebabkan oleh infeksi bakteri antara lain:';
const String _notEffective =
    'Flu, Pilek, Batuk, Sakit Kepala, atau penyakit lain yang disebabkan oleh virus (Hovind et al., 2024).';

class _EducationIndicationsScreenState extends State<EducationIndicationsScreen>
    with EducationAudioPage {
  bool _isLoading = true;

  @override
  String get audioPageTitle => 'Kapan Antibiotik Diperlukan?';

  @override
  List<EducationAudioSection> buildAudioSections() {
    String speak(String text) => EducationAudioPage.withoutCitation(text);
    return [
      EducationAudioSection(title: 'Pengantar', lines: [_intro]),
      for (final disease in _diseases)
        EducationAudioSection(
          title: disease['title']!,
          lines: [
            '${disease['title']!.replaceAll('/', ' atau ')}, '
                'disebabkan oleh ${disease['subtitle']}.',
          ],
        ),
      EducationAudioSection(
        title: 'Tidak efektif untuk',
        lines: ['Tidak efektif untuk: ${speak(_notEffective)}'],
      ),
    ];
  }

  @override
  void dispose() {
    disposeAudio();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    initAudio();
    _fetchData();
  }

  Future<void> _fetchData() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      prepareAudio();
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Column(
          children: [
            _buildHeader(context, isLoading: _isLoading),
            Expanded(
              child: _isLoading
                  ? SingleChildScrollView(child: _buildShimmerContent())
                  : buildAudioBody(
                      builder: (bottomPadding) => SingleChildScrollView(
                        padding: EdgeInsets.only(bottom: bottomPadding),
                        child: _buildContent(context, this),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerContent() {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceSecondary,
      highlightColor: AppColors.surfaceCool,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 26),
            Container(
              width: double.infinity,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.surfacePrimary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 220,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.surfacePrimary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.surfacePrimary,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.surfacePrimary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 160,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: AppColors.surfacePrimary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: 100,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: AppColors.surfacePrimary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.surfacePrimary, width: 1.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePrimary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 120,
                            height: 16,
                            decoration: BoxDecoration(
                              color: AppColors.surfacePrimary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppColors.surfacePrimary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 180,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppColors.surfacePrimary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildHeader(BuildContext context, {required bool isLoading}) {
  final isSmallScreen = MediaQuery.of(context).size.width < 360;

  return Container(
    height: 115,
    width: double.infinity,
    color: AppColors.primary,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SafeArea(
        bottom: false,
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
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: AppColors.surfacePrimary,
                  ),
                ),
              ),
            const SizedBox(width: 14),
            Expanded(
              child: isLoading
                  ? Shimmer.fromColors(
                      baseColor: AppColors.accent,
                      highlightColor: AppColors.primary,
                      child: Container(
                        width: 200,
                        height: 22,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    )
                  : Text(
                      'Kapan Antibiotik Diperlukan?',
                      style: AppTextStyles.titleLarge.copyWith(
                        fontSize: isSmallScreen ? 24 : 20,
                        color: AppColors.textWhite,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildContent(BuildContext context, EducationAudioPage audio) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        const SizedBox(height: 20),
        audio.buildListenCard(),
        const SizedBox(height: 22),
        audio.audioSection(
          0,
          borderRadius: 6,
          child: Text(
            _intro,
            style: AppTextStyles.bodyMedium.copyWith(fontSize: 18),
          ),
        ),
        const SizedBox(height: 16),
        _buildList(context, audio),
        const SizedBox(height: 12),
        audio.audioSection(
          _diseases.length + 1,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFEE4E2),
              border: Border.all(color: AppColors.error, width: 1.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(
                children: [
                  Image.asset(imgAlert, height: 56),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tidak efektif untuk:',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _notEffective,
                          style: AppTextStyles.bodyMedium.copyWith(height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 60),
      ],
    ),
  );
}

const List<Map<String, String>> _diseases = [
  {
    'title': 'Tuberkulosis/TBC',
    'subtitle': 'Mycobacterium tuberculosis',
    'image': imgDiseaseTuberculosis,
  },
  {
    'title': 'Demam tifoid/Tipes',
    'subtitle': 'Salmonella Typhi',
    'image': imgDiseaseTyphoid,
  },
  {
    'title': 'Gonore',
    'subtitle': 'Neisseria gonorrhoeae',
    'image': imgDiseaseGonorrhea,
  },
  {
    'title': 'Sifilis',
    'subtitle': 'Treponema pallidum',
    'image': imgDiseaseSyphilis,
  },
  {
    'title': 'Infeksi saluran kemih (ISK)',
    'subtitle': 'Escherichia coli',
    'image': imgDiseaseUti,
  },
  {
    'title': 'Pneumonia',
    'subtitle': 'Streptococcus pneumoniae',
    'image': imgDiseasePneumonia,
  },
  {
    'title': 'Radang tenggorokan streptokokus',
    'subtitle': 'Streptococcus pyogenes',
    'image': imgDiseaseStrepThroat,
  },
  {
    'title': 'Kolera',
    'subtitle': 'Vibrio cholerae',
    'image': imgDiseaseCholera,
  },
  {
    'title': 'Kusta',
    'subtitle': 'Mycobacterium leprae',
    'image': imgDiseaseLeprosy,
  },
  {
    'title': 'Leptospirosis',
    'subtitle': 'Leptospira spp.',
    'image': imgDiseaseLeptospirosis,
  },
];

Widget _buildList(BuildContext context, EducationAudioPage audio) {
  const item = _diseases;

  return ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: item.length,
    padding: EdgeInsets.zero,
    itemBuilder: (context, index) {
      final menu = item[index];

      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: audio.audioSection(
          index + 1,
          borderRadius: 12,
          child: CustomListCard(
            backgroundColor: audio.isCurrentAudioSection(index + 1)
                ? AppColors.surfaceAccent
                : null,
            title: menu['title']!,
            subtitle: menu['subtitle']!,
            subtitleStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
            image: Image.asset(menu['image']!),
            color: audio.isCurrentAudioSection(index + 1)
                ? AppColors.surfacePrimary
                : const Color(0xFFFDE9D9),
          ),
        ),
      );
    },
  );
}
