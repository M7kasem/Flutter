import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:foda/blocs/cart_cubit.dart';
import 'package:foda/repositories/food_repository.dart';
import 'package:foda/themes/app_theme.dart';
import 'package:foda/views/welcome_screen.dart';

/// Root application widget configuring [CartCubit] and the FODA theme.
class FodaApp extends StatelessWidget {
  final FoodRepository foodRepository;

  const FodaApp({
    super.key,
    required this.foodRepository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CartCubit>(
      create: (_) => CartCubit(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FODA Food Delivery',
        theme: AppTheme.theme,
        home: WelcomeScreen(foodRepository: foodRepository),
      ),
    );
  }
}
