import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_handler.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remote;

  const ProductRepositoryImpl({required ProductRemoteDataSource remote})
      : _remote = remote;

  @override
  EitherFailure<List<ProductEntity>> getProducts({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final models = await _remote.getProducts(page: page, limit: limit);
      return Right(models);
    } on AppException catch (e) {
      return Left(ErrorHandler.toFailure(e));
    }
  }

  @override
  EitherFailure<ProductEntity> getProductById(String id) async {
    try {
      final model = await _remote.getProductById(id);
      return Right(model);
    } on AppException catch (e) {
      return Left(ErrorHandler.toFailure(e));
    }
  }
}
