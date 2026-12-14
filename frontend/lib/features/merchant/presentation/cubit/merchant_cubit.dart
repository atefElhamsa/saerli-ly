import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../citizen/domain/repositories/citizen_repository.dart';
import '../../domain/repositories/merchant_repository.dart';
import 'merchant_state.dart';

class MerchantCubit extends Cubit<MerchantState> {
  final MerchantRepository _merchantRepo;
  final CitizenRepository _citizenRepo;

  MerchantCubit(this._merchantRepo, this._citizenRepo)
      : super(const MerchantState());

  Future<void> loadDashboard() async {
    emit(state.copyWith(status: MerchantLoadStatus.loading, clearError: true));

    final dashRes = await _merchantRepo.getMerchantDashboard();
    await dashRes.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: MerchantLoadStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (dash) async {
        final catsRes = await _citizenRepo.getCategories();
        final categories = catsRes.fold((_) => state.categories, (c) => c);

        final productsRes = dash.isSetupComplete
            ? await _merchantRepo.getMyProducts(search: state.searchQuery)
            : null;
        final products =
            productsRes?.fold((_) => state.products, (p) => p) ?? [];

        emit(
          state.copyWith(
            status: MerchantLoadStatus.loaded,
            dashboard: dash,
            categories: categories,
            products: products,
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> searchProducts(String query) async {
    emit(state.copyWith(searchQuery: query));
    final res = await _merchantRepo.getMyProducts(search: query);
    res.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (items) => emit(state.copyWith(products: items, clearError: true)),
    );
  }

  Future<MerchantSummaryEntity?> saveShopInfo({
    required String shopName,
    required String city,
    required String address,
    required double lat,
    required double lng,
  }) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final res = await _merchantRepo.saveShopInfo(
      shopName: shopName,
      city: city,
      address: address,
      lat: lat,
      lng: lng,
    );
    return res.fold(
      (f) {
        emit(state.copyWith(isActionLoading: false, errorMessage: f.message));
        return null;
      },
      (summary) {
        emit(state.copyWith(isActionLoading: false));
        loadDashboard();
        return summary;
      },
    );
  }

  Future<bool> saveProduct({
    int? existingId,
    required String name,
    required double price,
    required String unit,
    required int categoryId,
    required String expiryDate,
    XFile? pickedImage,
    String? currentImageUrl,
    String? description,
  }) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));

    String? imageUrl = currentImageUrl;
    if (pickedImage != null) {
      final uploadRes = await _merchantRepo.uploadImage(pickedImage);
      final uploaded = uploadRes.fold((f) {
        emit(state.copyWith(isActionLoading: false, errorMessage: f.message));
        return null;
      }, (url) => url);
      if (uploaded == null) return false;
      imageUrl = uploaded;
    }

    final res = existingId == null
        ? await _merchantRepo.createProduct(
            name: name,
            price: price,
            unit: unit,
            categoryId: categoryId,
            expiryDate: expiryDate,
            imageUrl: imageUrl,
            description: description,
          )
        : await _merchantRepo.updateProduct(
            existingId,
            name: name,
            price: price,
            unit: unit,
            categoryId: categoryId,
            expiryDate: expiryDate,
            imageUrl: imageUrl,
            description: description,
          );

    return res.fold(
      (f) {
        emit(state.copyWith(isActionLoading: false, errorMessage: f.message));
        return false;
      },
      (_) {
        emit(state.copyWith(isActionLoading: false));
        loadDashboard();
        return true;
      },
    );
  }

  Future<bool> deleteProduct(int id) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final res = await _merchantRepo.deleteProduct(id);
    return res.fold(
      (f) {
        emit(state.copyWith(isActionLoading: false, errorMessage: f.message));
        return false;
      },
      (_) {
        emit(state.copyWith(isActionLoading: false));
        loadDashboard();
        return true;
      },
    );
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
