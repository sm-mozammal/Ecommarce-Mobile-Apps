import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_products_usecase.dart';
import 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final GetProductsUseCase _getProducts;

  static const int _pageSize = 20;

  ProductCubit({required GetProductsUseCase getProducts})
      : _getProducts = getProducts,
        super(const ProductInitial());

  /// Initial load or pull-to-refresh (page=1)
  Future<void> fetchProducts() async {
    emit(const ProductLoading());

    final result = await _getProducts(page: 1, limit: _pageSize);

    result.fold(
      (failure) => emit(ProductFailure(message: failure.message)),
      (products) => emit(ProductLoaded(
        products: products,
        hasMore: products.length >= _pageSize,
        currentPage: 1,
      )),
    );
  }

  /// Pagination — append next page to existing list
  Future<void> fetchMore() async {
    final current = state;
    if (current is! ProductLoaded || !current.hasMore) return;

    emit(ProductLoadingMore(currentProducts: current.products));

    final nextPage = current.currentPage + 1;
    final result = await _getProducts(page: nextPage, limit: _pageSize);

    result.fold(
      (failure) => emit(ProductFailure(message: failure.message)),
      (newProducts) => emit(current.copyWith(
        products: [...current.products, ...newProducts],
        hasMore: newProducts.length >= _pageSize,
        currentPage: nextPage,
      )),
    );
  }
}
