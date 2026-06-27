import '../../../../core/network/dio_client.dart';
import '../models/user_model.dart';

abstract class HomeRemoteDataSource {
  Future<List<UserModel>> fetchRandomUsers({int results = 20});
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final DioClient _dioClient;

  HomeRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<UserModel>> fetchRandomUsers({int results = 20}) async {
    final response = await _dioClient.get(
      '',
      queryParameters: {
        'results': results,
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final resultsList = response.data['results'] as List<dynamic>? ?? [];
      return resultsList
          .map((userJson) => UserModel.fromJson(userJson as Map<String, dynamic>))
          .toList();
    } else {
      throw ServerException('Failed to load users from RandomUser API.');
    }
  }
}
