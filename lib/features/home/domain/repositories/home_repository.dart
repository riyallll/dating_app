import 'package:dating_app/features/home/data/models/user_model.dart';

abstract class HomeRepository {
  Future<List<UserModel>> getRandomUsers({int results = 20});
}
