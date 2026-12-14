import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/admin_entities.dart';
import '../../domain/repositories/admin_repository.dart';
import 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  final AdminRepository _repo;

  AdminCubit(this._repo) : super(const AdminState());

  Future<void> loadAll() async {
    emit(state.copyWith(status: AdminLoadStatus.loading, clearError: true));
    final statsRes = await _repo.getStats();
    final merchantsRes = await _repo.getMerchants(
      search: state.search,
      status: state.filter,
    );
    final catsRes = await _repo.getCategories();

    statsRes.fold(
      (f) => emit(
        state.copyWith(status: AdminLoadStatus.error, errorMessage: f.message),
      ),
      (stats) {
        final merchants = merchantsRes.fold((_) => state.merchants, (m) => m);
        final cats = catsRes.fold((_) => state.categories, (c) => c);
        emit(
          state.copyWith(
            status: AdminLoadStatus.loaded,
            stats: stats,
            merchants: merchants,
            categories: cats,
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> fetchMerchants({
    String? search,
    AdminMerchantFilter? filter,
  }) async {
    final nextSearch = search ?? state.search;
    final nextFilter = filter ?? state.filter;
    emit(state.copyWith(search: nextSearch, filter: nextFilter));

    final res = await _repo.getMerchants(search: nextSearch, status: nextFilter);
    res.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (items) => emit(state.copyWith(merchants: items, clearError: true)),
    );
  }

  Future<AdminMerchantEntity?> getMerchantDetails(int id) async {
    final res = await _repo.getMerchantDetails(id);
    return res.fold((f) {
      emit(state.copyWith(errorMessage: f.message));
      return null;
    }, (m) => m);
  }

  Future<bool> activateMerchant(
    int id, {
    required int days,
    String? note,
    bool renew = false,
  }) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final res = await _repo.activateMerchant(
      id,
      days: days,
      note: note,
      renew: renew,
    );
    return res.fold(
      (f) {
        emit(state.copyWith(isActionLoading: false, errorMessage: f.message));
        return false;
      },
      (_) {
        emit(state.copyWith(isActionLoading: false));
        loadAll();
        return true;
      },
    );
  }

  Future<bool> deactivateMerchant(int id) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final res = await _repo.deactivateMerchant(id);
    return res.fold(
      (f) {
        emit(state.copyWith(isActionLoading: false, errorMessage: f.message));
        return false;
      },
      (_) {
        emit(state.copyWith(isActionLoading: false));
        loadAll();
        return true;
      },
    );
  }

  Future<bool> saveCategory({int? id, required String name}) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final res = id == null
        ? await _repo.createCategory(name)
        : await _repo.updateCategory(id, name);
    return res.fold(
      (f) {
        emit(state.copyWith(isActionLoading: false, errorMessage: f.message));
        return false;
      },
      (_) {
        emit(state.copyWith(isActionLoading: false));
        loadAll();
        return true;
      },
    );
  }

  Future<bool> deleteCategory(int id) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final res = await _repo.deleteCategory(id);
    return res.fold(
      (f) {
        emit(state.copyWith(isActionLoading: false, errorMessage: f.message));
        return false;
      },
      (_) {
        emit(state.copyWith(isActionLoading: false));
        loadAll();
        return true;
      },
    );
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
