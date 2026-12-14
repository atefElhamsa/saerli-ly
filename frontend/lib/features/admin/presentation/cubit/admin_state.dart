import 'package:equatable/equatable.dart';
import '../../../citizen/domain/entities/category_entity.dart';
import '../../domain/entities/admin_entities.dart';
import '../../domain/repositories/admin_repository.dart';

enum AdminLoadStatus { initial, loading, loaded, error }

class AdminState extends Equatable {
  final AdminLoadStatus status;
  final AdminStatsEntity? stats;
  final List<AdminMerchantEntity> merchants;
  final List<CategoryEntity> categories;
  final AdminMerchantFilter filter;
  final String search;
  final bool isActionLoading;
  final String? errorMessage;

  const AdminState({
    this.status = AdminLoadStatus.initial,
    this.stats,
    this.merchants = const [],
    this.categories = const [],
    this.filter = AdminMerchantFilter.all,
    this.search = '',
    this.isActionLoading = false,
    this.errorMessage,
  });

  AdminState copyWith({
    AdminLoadStatus? status,
    AdminStatsEntity? stats,
    List<AdminMerchantEntity>? merchants,
    List<CategoryEntity>? categories,
    AdminMerchantFilter? filter,
    String? search,
    bool? isActionLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AdminState(
      status: status ?? this.status,
      stats: stats ?? this.stats,
      merchants: merchants ?? this.merchants,
      categories: categories ?? this.categories,
      filter: filter ?? this.filter,
      search: search ?? this.search,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        stats,
        merchants,
        categories,
        filter,
        search,
        isActionLoading,
        errorMessage,
      ];
}
