import 'package:equatable/equatable.dart';

import '../../domain/entities/product_entity.dart';

sealed class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {
  const ProductInitial();
}

class ProductLoading extends ProductState {
  const ProductLoading();
}

/// Emitted when fetching more pages (keeps existing list visible)
class ProductLoadingMore extends ProductState {
  final List<ProductEntity> currentProducts;

  const ProductLoadingMore({required this.currentProducts});

  @override
  List<Object?> get props => [currentProducts];
}

class ProductLoaded extends ProductState {
  final List<ProductEntity> products;
  final bool hasMore;
  final int currentPage;

  const ProductLoaded({
    required this.products,
    required this.hasMore,
    required this.currentPage,
  });

  ProductLoaded copyWith({
    List<ProductEntity>? products,
    bool? hasMore,
    int? currentPage,
  }) =>
      ProductLoaded(
        products: products ?? this.products,
        hasMore: hasMore ?? this.hasMore,
        currentPage: currentPage ?? this.currentPage,
      );

  @override
  List<Object?> get props => [products, hasMore, currentPage];
}

class ProductFailure extends ProductState {
  final String message;

  const ProductFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
