import 'package:flutter/material.dart';
import 'package:foda/app.dart';
import 'package:foda/repositories/local_auth_repository.dart';
import 'package:foda/repositories/mock_food_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    FodaApp(
      foodRepository: MockFoodRepository(),
      authRepository: LocalAuthRepository(),
    ),
  );
}
