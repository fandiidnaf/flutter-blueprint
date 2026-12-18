import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/features/example/data/datasource/example_remote_datasource.dart';
import 'package:flutter_blueprint/features/example/data/repository/example_repository_impl.dart';
import 'package:flutter_blueprint/features/example/domain/repository/example_repository.dart';
import 'package:flutter_blueprint/features/example/presentation/cubit/example_cubit.dart';
import 'package:get_it/get_it.dart';

/// Registers dependencies for the `example` Clean Architecture reference feature.
void registerExampleModule(GetIt sl) {
  sl
    ..registerLazySingleton<ExampleRemoteDataSource>(
      ExampleRemoteDataSourceImpl.new,
    )
    ..registerLazySingleton<ExampleRepository>(
      () => ExampleRepositoryImpl(
        remoteDataSource: sl<ExampleRemoteDataSource>(),
        logger: sl<AppLogger>(),
      ),
    )
    ..registerFactory<ExampleCubit>(
      () => ExampleCubit(repository: sl<ExampleRepository>()),
    );
}
