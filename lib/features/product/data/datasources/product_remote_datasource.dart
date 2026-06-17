import 'package:dio/dio.dart';

import '../../../../core/error/error_handler.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/typedefs.dart';
import '../models/product_model.dart';

abstract interface class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts({int page, int limit});
  Future<ProductModel> getProductById(String id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final DioClient _client;

  const ProductRemoteDataSourceImpl({required DioClient client})
      : _client = client;

  @override
  Future<List<ProductModel>> getProducts({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final res = await _client.get<JsonMap>(
        '/categories/',
        // queryParameters: {'page': page, 'limit': limit},
      );

      // Supports { data: [...] } or bare [...] responses
      final raw = res.data!;
      final list = (raw['data'] ?? raw['products'] ?? raw) as List<dynamic>;

      return list
          .map((e) => ProductModel.fromJson(e as JsonMap))
          .toList();
    } on DioException catch (e) {
      throw ErrorHandler.fromDioException(e);
    } catch (e) {
      throw ServerException(message: 'Failed to parse products: $e');
    }
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    try {
      final res = await _client.get<JsonMap>('/products/$id');
      final raw = res.data!;
      final data = (raw['data'] ?? raw) as JsonMap;
      return ProductModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorHandler.fromDioException(e);
    } catch (e) {
      throw ServerException(message: 'Failed to parse product: $e');
    }
  }
}
