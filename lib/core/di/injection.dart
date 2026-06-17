import 'package:dio/dio.dart';
import 'package:ecommerce_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:ecommerce_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:ecommerce_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ecommerce_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:ecommerce_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:ecommerce_app/features/product/data/datasources/product_remote_datasource.dart';
import 'package:ecommerce_app/features/product/data/repositories/product_repository_impl.dart';
import 'package:ecommerce_app/features/product/domain/repositories/product_repository.dart';
import 'package:ecommerce_app/features/product/domain/usecases/get_products_usecase.dart';
import 'package:ecommerce_app/features/product/presentation/cubit/product_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../config/app_config.dart';
import '../network/api_interceptor.dart';
import '../network/dio_client.dart';
import '../network/retry_interceptor.dart';
import '../services/secure_storage_service.dart';
import '../services/token_service.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // Guard against hot restart re-registering everything.
  // sl.reset() tears down all singletons and clears the registry.
  // if (sl.isRegistered<TokenService>()) {
  //   await sl.reset();
  // }

  _registerStorage();
  _registerNetwork();
  registerAuthDependencies();
  registerProductDependencies();
}

// ─── Storage ───────────────────────────────────────────────────────────────────

void _registerStorage() {
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ),
  );

  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(storage: sl()),
  );

  sl.registerLazySingleton<TokenService>(
    () => TokenService(secureStorage: sl()),
  );
}

// ─── Network ───────────────────────────────────────────────────────────────────

void _registerNetwork() {
  sl.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(milliseconds: AppConfig.connectTimeoutMs),
        receiveTimeout: const Duration(milliseconds: AppConfig.receiveTimeoutMs),
        headers: {
          AppConfig.contentTypeHeader: AppConfig.contentTypeJson,
          AppConfig.acceptHeader: AppConfig.contentTypeJson,
        },
      ),
    ),
    instanceName: 'rawDio',
  );

  sl.registerLazySingleton<ApiInterceptor>(
    () => ApiInterceptor(
      dio: sl<Dio>(instanceName: 'rawDio'),
      tokenService: sl(),
    ),
  );

  sl.registerLazySingleton<RetryInterceptor>(
    () => RetryInterceptor(dio: sl<Dio>(instanceName: 'rawDio')),
  );

  sl.registerLazySingleton<DioClient>(
    () => DioClient(apiInterceptor: sl(), retryInterceptor: sl()),
  );
}

// ─── Auth ──────────────────────────────────────────────────────────────────────

void registerAuthDependencies() {
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(client: sl()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remote: sl(), tokenService: sl()),
  );

  sl.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(repository: sl()),
  );

  sl.registerFactory<AuthCubit>(
    () => AuthCubit(loginUseCase: sl(), authRepository: sl()),
  );
}

// ─── Product ───────────────────────────────────────────────────────────────────

void registerProductDependencies() {
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(client: sl()),
  );

  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(remote: sl()),
  );

  sl.registerLazySingleton<GetProductsUseCase>(
    () => GetProductsUseCase(repository: sl()),
  );

  sl.registerFactory<ProductCubit>(
    () => ProductCubit(getProducts: sl()),
  );
}