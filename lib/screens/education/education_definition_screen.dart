import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smart_antibiotic/services/education_tts_service.dart';
import 'package:smart_antibiotic/utils/app_assets.dart';
import 'package:smart_antibiotic/utils/education_audio_page.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';

class EducationDefinitionScreen extends StatefulWidget {
  const EducationDefinitionScreen({super.key});

  @override
  State<EducationDefinitionScreen> createState() =>
      _EducationDefinitionScreenState();
}

const String _paragraph1 =
    'Antibiotik adalah senyawa yang menyasar bakteri, sehingga dipakai untuk mengobati dan mencegah infeksi bakteri. Secara teknis, istilah ini awalnya hanya untuk antimikroba yang berasal dari bakteri atau jamur, tetapi kini sering dipakai bersinonim dengan obat antibakteri. (Patel et al., 2023; Werth, 2026)';
const String _paragraph2 =
    'Antibiotik hanya digunakan bila ada bukti klinis atau laboratorium yang menunjukkan infeksi bakteri. Penggunaan untuk penyakit virus umumnya tidak tepat dan hanya menambah risiko komplikasi serta resistensi tanpa manfaat. (Werth, 2026)';
const String _paragraph3 =
    'Berdasarkan efeknya, antibiotik disebut bakterisidal (membunuh bakteri) atau bakteriostatik (menghambat pertumbuhan bakteri). Batas keduanya tidak mutlak, karena antibiotik bakteriostatik dapat membunuh sebagian bakteri yang peka, dan sebaliknya. (Werth, 2026)';
const String _reminder = 'Antibiotik hanya melawan bakteri, bukan virus.';

class _EducationDefinitionScreenState extends State<EducationDefinitionScreen>
    with EducationAudioPage {
  bool _isLoading = true;

  @override
  String get audioPageTitle => 'Apa itu Antibiotik?';

  @override
  List<EducationAudioSection> buildAudioSections() {
    String speak(String text) => EducationAudioPage.withoutCitation(text);
    return [
      EducationAudioSection(title: 'Pengertian', lines: [speak(_paragraph1)]),
      EducationAudioSection(
        title: 'Kapan digunakan',
        lines: [speak(_paragraph2)],
      ),
      EducationAudioSection(
        title: 'Bakterisidal & bakteriostatik',
        lines: [speak(_paragraph3)],
      ),
      EducationAudioSection(title: 'Ingat!', lines: ['Ingat! $_reminder']),
    ];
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
  void dispose() {
    disposeAudio();
    super.dispose();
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
                        child: _buildContent(this),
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
          children: [
            const SizedBox(height: 26),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.surfacePrimary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.surfacePrimary, width: 1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePrimary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePrimary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 180,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePrimary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePrimary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePrimary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 120,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePrimary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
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
                      width: 60,
                      height: 60,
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
                            width: 60,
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
                            width: 140,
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
                  width: 210,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              )
            else
              Text(
                'Apa itu Antibiotik?',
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

Widget _buildContent(EducationAudioPage audio) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        const SizedBox(height: 20),
        audio.buildListenCard(),
        const SizedBox(height: 22),
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.surfaceAccent,
            borderRadius: BorderRadius.circular(80),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Image.asset(imgEdu1),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE7ECF0)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                audio.audioSection(
                  0,
                  borderRadius: 6,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Antibiotik ',
                          style: AppTextStyles.bodyLarge,
                        ),
                        TextSpan(
                          text: _paragraph1.substring('Antibiotik '.length),
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                audio.audioSection(
                  1,
                  borderRadius: 6,
                  child: Text(
                    _paragraph2,
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 18),
                  ),
                ),
                const SizedBox(height: 16),
                audio.audioSection(
                  2,
                  borderRadius: 6,
                  child: Text(
                    _paragraph3,
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        audio.audioSection(
          3,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceAccent,
              border: Border.all(color: AppColors.primary, width: 1.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(
                children: [
                  Image.asset(imgShieldDefinition, height: 60),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ingat!',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _reminder,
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
