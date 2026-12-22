import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smart_antibiotic/services/education_tts_service.dart';
import 'package:smart_antibiotic/utils/education_audio_page.dart';

import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/custom_list_card.dart';

class EducationUsageScreen extends StatefulWidget {
  const EducationUsageScreen({super.key});

  @override
  State<EducationUsageScreen> createState() => _EducationUsageScreenState();
}

const String _intro =
    'Menurut Kemenkes RI (2021) cara penggunaan antibiotik yang benar yaitu:';

class _EducationUsageScreenState extends State<EducationUsageScreen>
    with EducationAudioPage {
  bool _isLoading = true;

  @override
  String get audioPageTitle => 'Cara Penggunaan Antibiotik';

  @override
  List<EducationAudioSection> buildAudioSections() {
    return [
      EducationAudioSection(title: 'Pengantar', lines: [_intro]),
      for (var i = 0; i < _usages.length; i++)
        EducationAudioSection(
          title: 'Poin ${i + 1}',
          lines: [_usages[i]['title']!],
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
              width: 240,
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
                                width: 180,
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
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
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
                      'Cara Penggunaan Antibiotik',
                      style: AppTextStyles.titleLarge.copyWith(
                        fontSize: isSmallScreen ? 24 : 21,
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
        SizedBox(height: 60),
      ],
    ),
  );
}

const List<Map<String, String>> _usages = [
  {
    'title':
        'Gunakan antibiotik sesuai resep dokter dan jangan mengonsumsinya tanpa pemeriksaan atau anjuran tenaga medis.',
    'image': imgUsagePrescription,
  },
  {
    'title':
        'Perhatikan dosis dan aturan pakai sesuai petunjuk dokter atau apoteker.',
    'image': imgUsageDosage,
  },
  {
    'title':
        'Minum antibiotik tepat waktu sesuai interval penggunaan yang telah ditentukan.',
    'image': imgUsageOnTime,
  },
  {
    'title':
        'Habiskan antibiotik sesuai lama pengobatan yang diresepkan, meskipun gejala sudah membaik.',
    'image': imgUsageComplete,
  },
  {
    'title':
        'Jangan berbagi antibiotik dengan orang lain, meskipun memiliki gejala penyakit yang sama.',
    'image': imgUsageNoSharing,
  },
  {
    'title': 'Jangan menggunakan sisa antibiotik dari pengobatan sebelumnya.',
    'image': imgUsageNoLeftover,
  },
  {
    'title':
        'Perhatikan aturan sebelum atau sesudah makan sesuai jenis antibiotik yang digunakan.',
    'image': imgUsageMeal,
  },
  {
    'title':
        'Jangan menggandakan dosis apabila lupa minum obat. Ikuti petunjuk pada kemasan atau tanyakan kepada apoteker.',
    'image': imgUsageNoDouble,
  },
  {
    'title':
        'Waspadai efek samping seperti mual, diare, ruam, atau reaksi alergi. Segera cari pertolongan medis jika mengalami sesak napas atau pembengkakan pada wajah.',
    'image': imgUsageSideEffect,
  },
  {
    'title':
        'Simpan antibiotik dengan benar sesuai petunjuk penyimpanan pada kemasan.',
    'image': imgUsageStorage,
  },
];

Widget _buildList(BuildContext context, EducationAudioPage audio) {
  const item = _usages;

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
            titleStyle: AppTextStyles.bodyMedium.copyWith(height: 1.35),
            image: Image.asset(menu['image']!),
            color: audio.isCurrentAudioSection(index + 1)
                ? AppColors.surfacePrimary
                : const Color(0xFFE0EDFA),
            crossAxisAlignment: CrossAxisAlignment.start,
          ),
        ),
      );
    },
  );
}
