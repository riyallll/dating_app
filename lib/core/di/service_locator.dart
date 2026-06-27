import 'package:get_it/get_it.dart';
import '../network/dio_client.dart';
import '../../features/home/data/datasources/home_remote_data_source.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  // Network
  sl.registerLazySingleton<DioClient>(() => DioClient());

  // Data sources
  sl.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Repositories
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(remoteDataSource: sl<HomeRemoteDataSource>()),
  );

  // Blocs
  sl.registerFactory<HomeBloc>(
    () => HomeBloc(repository: sl<HomeRepository>()),
  );
}
