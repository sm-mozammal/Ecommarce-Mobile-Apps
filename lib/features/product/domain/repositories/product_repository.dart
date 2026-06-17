import '../../../../core/utils/typedefs.dart';
import '../entities/product_entity.dart';

abstract interface class ProductRepository {
  /// GET /products?page=&limit=
  EitherFailure<List<ProductEntity>> getProducts({
    int page = 1,
    int limit = 20,
  });

  /// GET /products/:id
  EitherFailure<ProductEntity> getProductById(String id);
}
