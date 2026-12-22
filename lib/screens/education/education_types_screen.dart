import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smart_antibiotic/services/education_tts_service.dart';
import 'package:smart_antibiotic/utils/education_audio_page.dart';
import 'package:smart_antibiotic/utils/custom_list_card.dart';

import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';

class EducationTypesScreen extends StatefulWidget {
  const EducationTypesScreen({super.key});

  @override
  State<EducationTypesScreen> createState() => _EducationTypesScreenState();
}

const String _intro =
    'Antibiotik membunuh atau menghentikan pertumbuhan bakteri dengan cara berbeda, dan dikelompokkan menjadi golongan berdasarkan kemiripan struktur dan cara kerjanya. (Werth, 2026)';
const String _note =
    'Setiap golongan memiliki spektrum dan cara kerja yang berbeda. Antibiotik hanya untuk infeksi bakteri, bukan infeksi virus seperti flu. (Werth, 2026)';

class _EducationTypesScreenState extends State<EducationTypesScreen>
    with EducationAudioPage {
  bool _isLoading = true;

  @override
  String get audioPageTitle => 'Jenis-jenis Antibiotik';

  @override
  List<EducationAudioSection> buildAudioSections() {
    String speak(String text) => EducationAudioPage.withoutCitation(text);
    return [
      EducationAudioSection(title: 'Pengantar', lines: [speak(_intro)]),
      for (final type in _types)
        EducationAudioSection(
          title: type['title']!,
          lines: [
            '${type['title']}.',
            'Golongan: ${type['group']}.',
            'Contoh: ${type['example']}.',
          ],
        ),
      EducationAudioSection(title: 'Catatan', lines: [speak(_note)]),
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
                                width: double.infinity,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: AppColors.surfacePrimary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: 130,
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
                  horizontal: 14,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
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
                  decoration: BoxDecoration(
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
            if (isLoading)
              Shimmer.fromColors(
                baseColor: AppColors.accent,
                highlightColor: AppColors.primary,
                child: Container(
                  width: 240,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              )
            else
              Text(
                'Jenis-jenis Antibiotik',
                style: AppTextStyles.titleLarge.copyWith(
                  color: AppColors.textWhite,
                ),
              ),
            const Spacer(),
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
        const SizedBox(height: 30),
        audio.audioSection(
          6,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceAccent,
              border: Border.all(color: AppColors.primary, width: 1.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Image.asset(imgShield, height: 50),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _note,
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

const List<Map<String, String>> _types = [
  {
    'title': 'Merusak dinding sel bakteri',
    'group': 'Beta-laktam (penisilin, sefalosporin, karbapenem), glikopeptida',
    'example': 'Amoksisilin, sefazolin, meropenem; vankomisin',
    'image': imgTypeCellWall,
  },
  {
    'title': 'Merusak membran sel bakteri',
    'group': 'Lipopeptida siklik, polimiksin',
    'example': 'Daptomisin, kolistin',
    'image': imgTypeCellMembrane,
  },
  {
    'title': 'Menghambat sintesis protein',
    'group':
        'Tetrasiklin, makrolida, aminoglikosida, linkosamida, oksazolidinon',
    'example': 'Doksisiklin, azitromisin, gentamisin, klindamisin, linezolid',
    'image': imgTypeProteinSynthesis,
  },
  {
    'title': 'Mengganggu DNA bakteri',
    'group': 'Fluorokuinolon',
    'example': 'Siprofloksasin, levofloksasin',
    'image': imgTypeDna,
  },
  {
    'title': 'Menghambat pembuatan asam folat',
    'group': 'Sulfonamida, trimetoprim',
    'example': 'Sulfametoksazol, kotrimoksazol',
    'image': imgTypeFolicAcid,
  },
];

Widget _buildList(BuildContext context, EducationAudioPage audio) {
  const item = _types;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ListView.builder(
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
                image: Image.asset(menu['image']!),
                color: audio.isCurrentAudioSection(index + 1)
                    ? AppColors.surfacePrimary
                    : const Color(0xFFE0EDFA),
                crossAxisAlignment: CrossAxisAlignment.start,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabeledText('Golongan', menu['group']!),
                    const SizedBox(height: 2),
                    _buildLabeledText('Contoh', menu['example']!),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      Text(
        '(Patel et al., 2023; Werth, 2026)',
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
    ],
  );
}

Widget _buildLabeledText(String label, String value) {
  return Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$label: ',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        TextSpan(text: value),
      ],
    ),
    style: AppTextStyles.bodyMedium.copyWith(
      fontSize: 15,
      height: 1.35,
      color: AppColors.textSecondary,
    ),
  );
}
