import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smart_antibiotic/services/education_tts_service.dart';
import 'package:smart_antibiotic/utils/education_audio_page.dart';
import 'package:smart_antibiotic/utils/app_assets.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';

class EducationResistanceScreen extends StatefulWidget {
  const EducationResistanceScreen({super.key});

  @override
  State<EducationResistanceScreen> createState() =>
      _EducationResistanceScreenState();
}

const String _definitionBody =
    'artinya kuman menjadi “kebal”, sehingga obat antibiotik tidak lagi mempan. Akibatnya, infeksi yang tadinya mudah diobati bisa menjadi sulit atau tidak bisa diobati. Pada 2023, sekitar 1 dari 6 infeksi bakteri sudah kebal terhadap antibiotik. (World Health Organization [WHO], 2026)';
const String _effect =
    'Sakit jadi lebih lama dan lebih berat, pilihan obat makin sedikit, dan biaya berobat makin mahal.';
const List<String> _actions = [
  'Minum antibiotik hanya jika diresepkan dokter.',
  'Ikuti dosis dan lama minum sesuai anjuran.',
  'Cuci tangan, jaga kebersihan, dan ikuti vaksinasi.',
];

const List<String> _causes = [
  'Minum antibiotik padahal sakitnya karena virus, seperti flu atau batuk pilek biasa.',
  'Membeli dan minum antibiotik sendiri tanpa resep.',
  'Minum tidak sesuai aturan: dosis salah, atau berhenti atau memperpanjang sendiri.',
  'Penggunaan antibiotik berlebihan pada hewan ternak.',
  'Kebersihan dan sanitasi yang buruk, sehingga infeksi mudah menyebar.',
];

class _EducationResistanceScreenState extends State<EducationResistanceScreen>
    with EducationAudioPage {
  bool _isLoading = true;

  @override
  String get audioPageTitle => 'Resistensi Antibiotik';

  @override
  List<EducationAudioSection> buildAudioSections() {
    String speak(String text) => EducationAudioPage.withoutCitation(text);
    return [
      EducationAudioSection(
        title: 'Pengertian',
        lines: [speak('Resistensi antibiotik $_definitionBody')],
      ),
      EducationAudioSection(
        title: 'Kenapa bisa terjadi?',
        lines: ['Kenapa bisa terjadi?', ..._causes],
      ),
      EducationAudioSection(
        title: 'Apa akibatnya?',
        lines: ['Apa akibatnya?', _effect],
      ),
      EducationAudioSection(
        title: 'Apa yang bisa kita lakukan?',
        lines: ['Apa yang bisa kita lakukan?', ..._actions],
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
    await Future.delayed(const Duration(milliseconds: 900));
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
            Center(
              child: Container(
                width: double.infinity,
                height: 135,
                decoration: BoxDecoration(
                  color: AppColors.surfacePrimary,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 26),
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
              width: double.infinity,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.surfacePrimary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 200,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.surfacePrimary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 36),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.surfacePrimary),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 180,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePrimary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (int i = 0; i < 4; i++) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(top: 4, right: 8),
                            decoration: BoxDecoration(
                              color: AppColors.surfacePrimary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 16,
                              decoration: BoxDecoration(
                                color: AppColors.surfacePrimary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (i < 3) const SizedBox(height: 10),
                    ],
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
            if (isLoading)
              Shimmer.fromColors(
                baseColor: AppColors.accent,
                highlightColor: AppColors.primary,
                child: Container(
                  width: 240,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              )
            else
              Text(
                'Resistensi Antibiotik',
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        audio.buildListenCard(),
        const SizedBox(height: 22),
        Center(child: Image.asset(imgResistance, height: 130)),
        const SizedBox(height: 26),
        audio.audioSection(
          0,
          borderRadius: 6,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Resistensi antibiotik ',
                  style: AppTextStyles.bodyLarge,
                ),
                TextSpan(
                  text: _definitionBody,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 18,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        audio.audioSection(
          1,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFEE4E2),
              border: Border.all(color: AppColors.error, width: 1.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kenapa bisa terjadi?',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ..._causes.map((text) => _buildBulletItem(text)),
                  SizedBox(height: 10),
                  Text(
                    '(Patel et al., 2023; Werth, 2026; WHO, 2026)',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        audio.audioSection(
          2,
          child: _buildInfoBox(
            title: 'Apa akibatnya?',
            backgroundColor: const Color(0xFFFEF0C7),
            borderColor: const Color(0xFFB54708),
            children: [
              Text(
                _effect,
                style: AppTextStyles.bodyMedium.copyWith(height: 1.6),
              ),
            ],
            source: '(WHO, 2026)',
          ),
        ),
        const SizedBox(height: 16),
        audio.audioSection(
          3,
          child: _buildInfoBox(
            title: 'Apa yang bisa kita lakukan?',
            backgroundColor: const Color(0xFFE3F4E3),
            borderColor: AppColors.success,
            leading: Image.asset(imgShieldResistance, height: 40),
            children: _actions.map((text) => _buildBulletItem(text)).toList(),
            source: '(Werth, 2026; WHO, 2026)',
          ),
        ),
        SizedBox(height: 60),
      ],
    ),
  );
}

Widget _buildBulletItem(String text) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text('• ', style: AppTextStyles.bodyMedium),
      ),
      Expanded(
        child: Text(
          text,
          style: AppTextStyles.bodyMedium.copyWith(height: 1.6),
        ),
      ),
    ],
  );
}

Widget _buildInfoBox({
  required String title,
  required Color backgroundColor,
  required Color borderColor,
  required List<Widget> children,
  required String source,
  Widget? leading,
}) {
  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: backgroundColor,
      border: Border.all(color: borderColor, width: 1.5),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leading != null) ...[leading, const SizedBox(width: 10)],
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ...children,
          const SizedBox(height: 10),
          Text(source, style: AppTextStyles.bodyMedium),
        ],
      ),
    ),
  );
}
