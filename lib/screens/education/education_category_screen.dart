import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:smart_antibiotic/providers/antibiotic_provider.dart';
import 'package:smart_antibiotic/utils/app_assets.dart';
import 'package:smart_antibiotic/utils/app_colors.dart';
import 'package:smart_antibiotic/utils/app_text.dart';
import 'package:smart_antibiotic/utils/custom_category_card.dart';
import 'package:smart_antibiotic/utils/custom_search_bar.dart';
import 'package:smart_antibiotic/utils/app_loading.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:smart_antibiotic/utils/custom_skeleton.dart';
import 'package:smart_antibiotic/models/antibiotic_category_model.dart';

class EducationCategoryScreen extends StatefulWidget {
  const EducationCategoryScreen({super.key});

  @override
  State<EducationCategoryScreen> createState() =>
      _EducationCategoryScreenState();
}

class _EducationCategoryScreenState extends State<EducationCategoryScreen> {
  final searchController = TextEditingController();

  Timer? _searchTimer;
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
    await withMinLoading(provider.loadCategories);
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();

    _searchTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      context.read<AntibioticProvider>().searchCategories(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AntibioticProvider>(
      builder: (context, provider, child) {
        final isLoading = _isLoading || provider.isLoadingCategories;
        final hasSearch = searchController.text.trim().isNotEmpty;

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
                  searchController,
                  isLoading: isLoading,
                  onChanged: _onSearchChanged,
                ),
                Expanded(
                  child: isLoading
                      ? _buildSkeletonList(provider.categoryPlaceholderCount)
                      : hasSearch
                      ? _buildSearchResults(provider)
                      : _buildCategoryList(provider),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryList(AntibioticProvider provider) {
    if (provider.categoryError != null) {
      return _buildError(provider.categoryError!, () {
        provider.loadCategories();
      });
    }

    if (provider.categories.isEmpty) {
      return Center(
        child: Text(
          'Belum ada kategori antibiotik.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return _buildList(provider.categories);
  }

  Widget _buildSearchResults(AntibioticProvider provider) {
    if (provider.isSearching) {
      return _buildSkeletonList(
        provider.searchResults.isNotEmpty
            ? provider.searchResults.length
            : AntibioticProvider.defaultPlaceholderCount,
      );
    }

    if (provider.searchError != null) {
      return _buildError(provider.searchError!, () {
        provider.searchCategories(searchController.text);
      });
    }

    if (provider.searchResults.isEmpty) {
      return Center(
        child: Text(
          'Kategori antibiotik tidak ditemukan.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return _buildList(provider.searchResults);
  }

  Widget _buildSkeletonList(int count) {
    return CustomSkeleton(
      enabled: true,
      child: _buildList(
        List.generate(
          count,
          (index) => AntibioticCategoryModel(
            id: -1,
            name: 'Nama Kategori',
            antibioticsCount: 10,
          ),
        ),
      ),
    );
  }

  Widget _buildList(List<AntibioticCategoryModel> categories) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 40),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];

        return Padding(
          padding: EdgeInsets.only(
            top: index == 0 ? 20 : 0,
            bottom: 10,
            left: 20,
            right: 20,
          ),
          child: CustomCategoryCard(
            title: category.name,
            subtitle: '${category.antibioticsCount} Obat',
            image: category.image != null
                ? Image.network(
                    category.image!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset(imgManyPills, fit: BoxFit.contain);
                    },
                  )
                : Image.asset(imgManyPills, fit: BoxFit.contain),
            onTap: () {
              Navigator.pushNamed(
                context,
                '/education-antibiotik',
                arguments: {
                  'categoryId': category.id,
                  'categoryName': category.name,
                  'antibioticsCount': category.antibioticsCount,
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildError(String message, VoidCallback retry) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: retry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}

Widget _buildHeader(
  BuildContext context,
  TextEditingController searchController, {
  required bool isLoading,
  required ValueChanged<String> onChanged,
}) {
  return Container(
    height: 180,
    width: double.infinity,
    color: AppColors.primary,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SafeArea(
        bottom: false,
        child: CustomSkeleton(
          enabled: isLoading,
          onPrimary: true,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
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
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                          color: AppColors.surfacePrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Kategori Antibiotik',
                    style: AppTextStyles.titleLarge.copyWith(
                      color: AppColors.textWhite,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 16),
              CustomSearchBar(
                controller: searchController,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
