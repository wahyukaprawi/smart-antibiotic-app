import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:smart_antibiotic/models/antibiotic_model.dart';
import 'package:smart_antibiotic/providers/antibiotic_provider.dart';
import 'package:smart_antibiotic/utils/app_assets.dart';
import 'package:smart_antibiotic/utils/app_colors.dart';
import 'package:smart_antibiotic/utils/app_text.dart';
import 'package:smart_antibiotic/utils/custom_antibiotik_card.dart';
import 'package:smart_antibiotic/utils/app_loading.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:smart_antibiotic/utils/custom_skeleton.dart';

class EducationAntibiotikScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  final int? antibioticsCount;

  const EducationAntibiotikScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    this.antibioticsCount,
  });

  @override
  State<EducationAntibiotikScreen> createState() =>
      _EducationAntibiotikScreenState();
}

class _EducationAntibiotikScreenState extends State<EducationAntibiotikScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchData();
    });
  }

  Future<void> _fetchData() async {
    final provider = context.read<AntibioticProvider>();
    await withMinLoading(() => provider.loadAntibiotics(widget.categoryId));
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AntibioticProvider>(
      builder: (context, provider, child) {
        final isLoading = _isLoading || provider.isLoadingAntibiotics;
        final placeholderCount =
            widget.antibioticsCount ??
            AntibioticProvider.defaultPlaceholderCount;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          child: Scaffold(
            body: Column(
              children: [
                _buildHeader(
                  context,
                  categoryName: widget.categoryName,
                  isLoading: isLoading,
                  count: isLoading
                      ? placeholderCount
                      : provider.antibiotics.length,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: isLoading
                        ? _buildSkeletonList(placeholderCount)
                        : _buildList(context, provider),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildList(BuildContext context, AntibioticProvider provider) {
    if (provider.antibioticError != null) {
      return Center(child: Text(provider.antibioticError!));
    }

    if (provider.antibiotics.isEmpty) {
      return const Center(
        child: Text('Belum ada antibiotik pada kategori ini.'),
      );
    }

    return _buildItems(provider.antibiotics);
  }

  Widget _buildSkeletonList(int count) {
    return CustomSkeleton(
      enabled: true,
      child: _buildItems(
        List.generate(
          count,
          (index) => AntibioticModel(
            id: -1,
            categoryId: widget.categoryId,
            name: 'Nama Antibiotik',
          ),
        ),
      ),
    );
  }

  Widget _buildItems(List<AntibioticModel> antibiotics) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 40),
      itemCount: antibiotics.length,
      itemBuilder: (context, index) {
        final antibiotic = antibiotics[index];

        return Padding(
          padding: EdgeInsets.only(top: index == 0 ? 20 : 0, bottom: 10),
          child: CustomAntibiotikCard(
            title: antibiotic.name,
            image: antibiotic.image != null
                ? Image.network(
                    antibiotic.image!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset(imgManyPills, fit: BoxFit.contain);
                    },
                  )
                : Image.asset(imgManyPills, fit: BoxFit.contain),
            onTap: () {
              Navigator.pushNamed(
                context,
                '/education-detail',
                arguments: {
                  'categoryId': widget.categoryId,
                  'antibioticId': antibiotic.id,
                },
              );
            },
          ),
        );
      },
    );
  }
}

Widget _buildHeader(
  BuildContext context, {
  required String categoryName,
  required bool isLoading,
  required int count,
}) {
  return Container(
    height: 186,
    width: double.infinity,
    clipBehavior: Clip.hardEdge,
    decoration: const BoxDecoration(color: AppColors.primary),
    child: Stack(
      children: [
        Positioned(
          top: -55,
          right: -55,
          child: Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accent,
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SafeArea(
            bottom: false,
            child: CustomSkeleton(
              enabled: isLoading,
              onPrimary: true,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton.leaf(
                    child: InkWell(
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
                  ),

                  const SizedBox(height: 12),

                  ...[
                    Text(
                      categoryName,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.textWhite,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '$count Obat',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontSize: 18,
                        color: AppColors.textWhite,
                      ),
                    ),
                  ],

                  const SizedBox(height: 2),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
