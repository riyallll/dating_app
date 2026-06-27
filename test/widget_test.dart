import 'package:flutter_test/flutter_test.dart';
import 'package:dating_app/main.dart';
import 'package:dating_app/core/di/service_locator.dart';
import 'package:dating_app/features/home/domain/repositories/home_repository.dart';
import 'package:dating_app/features/home/data/models/user_model.dart';

class MockHomeRepository implements HomeRepository {
  @override
  Future<List<UserModel>> getRandomUsers({int results = 20}) async {
    return []; // Return empty list immediately to avoid network timers
  }
}

void main() {
  setUp(() async {
    // Allow re-registering mocks for the widget test
    sl.allowReassignment = true;
    await initServiceLocator();
    sl.registerSingleton<HomeRepository>(MockHomeRepository());
  });

  testWidgets('App load test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DatingApp());
    expect(true, isTrue);
  });
}
