import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_data_source.dart';
import '../models/user_model.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remoteDataSource;

  HomeRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<UserModel>> getRandomUsers({int results = 20}) async {
    try {
      return await remoteDataSource.fetchRandomUsers(results: results);
    } catch (e) {
      rethrow;
    }
  }
}
