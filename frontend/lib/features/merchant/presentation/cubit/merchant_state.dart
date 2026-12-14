import 'package:equatable/equatable.dart';
import '../../../citizen/domain/entities/category_entity.dart';
import '../../domain/entities/merchant_profile_entity.dart';

enum MerchantLoadStatus { initial, loading, loaded, error }

class MerchantState extends Equatable {
  final MerchantLoadStatus status;
  final MerchantDashboardEntity? dashboard;
  final List<MerchantProductEntity> products;
  final List<CategoryEntity> categories;
  final String searchQuery;
  final bool isActionLoading;
  final String? errorMessage;

  const MerchantState({
    this.status = MerchantLoadStatus.initial,
    this.dashboard,
    this.products = const [],
    this.categories = const [],
    this.searchQuery = '',
    this.isActionLoading = false,
    this.errorMessage,
  });

  MerchantState copyWith({
    MerchantLoadStatus? status,
    MerchantDashboardEntity? dashboard,
    List<MerchantProductEntity>? products,
    List<CategoryEntity>? categories,
    String? searchQuery,
    bool? isActionLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MerchantState(
      status: status ?? this.status,
      dashboard: dashboard ?? this.dashboard,
      products: products ?? this.products,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        dashboard,
        products,
        categories,
        searchQuery,
        isActionLoading,
        errorMessage,
      ];
}
