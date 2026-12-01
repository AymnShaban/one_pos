part of '../../sales_imports.dart';

class SalesCategoryModel extends Equatable {
  final int parentCategoryId;
  final String? parentCategoryCode;
  final String? parentCategoryArName;
  final String? parentCategoryEnName;
  final int categoryId;
  final String categoryCode;
  final String categoryArName;
  final String categoryEnName;
  final String? categoryImage;
  final bool invisibleCategory;
  final bool stopedCategory;

  const SalesCategoryModel({
    required this.parentCategoryId,
    this.parentCategoryCode,
    this.parentCategoryArName,
    this.parentCategoryEnName,
    required this.categoryId,
    required this.categoryCode,
    required this.categoryArName,
    required this.categoryEnName,
    this.categoryImage,
    required this.invisibleCategory,
    required this.stopedCategory,
  });

  factory SalesCategoryModel.fromJson(Map<String, dynamic> json) {
    return SalesCategoryModel(
      parentCategoryId: json['parentCategoryId'] as int? ?? 0,
      parentCategoryCode: json['parentCategoryCode'] as String?,
      parentCategoryArName: json['parentCategoryArName'] as String?,
      parentCategoryEnName: json['parentCategoryEnName'] as String?,
      categoryId: json['categoryId'] as int? ?? 0,
      categoryCode: json['categoryCode'] as String? ?? '',
      categoryArName: json['categoryArName'] as String? ?? '',
      categoryEnName: json['categoryEnName'] as String? ?? '',
      categoryImage: json['categoryImage'] as String?,
      invisibleCategory: json['invisibleCategory'] as bool? ?? false,
      stopedCategory: json['stopedCategory'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
    parentCategoryId,
    categoryId,
    categoryCode,
    categoryArName,
    categoryEnName,
  ];
}
