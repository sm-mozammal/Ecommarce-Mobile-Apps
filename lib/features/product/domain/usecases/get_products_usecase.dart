import '../../../../core/utils/typedefs.dart';
import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

class GetProductsUseCase {
  final ProductRepository _repository;

  const GetProductsUseCase({required ProductRepository repository})
      : _repository = repository;

  EitherFailure<List<ProductEntity>> call({int page = 1, int limit = 20}) =>
      _repository.getProducts(page: page, limit: limit);
}
