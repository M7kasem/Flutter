import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:foda/blocs/cart_cubit.dart';
import 'package:foda/blocs/cart_state.dart';
import 'package:foda/components/app_scaffold.dart';
import 'package:foda/components/foda_button.dart';
import 'package:foda/models/food_item.dart';
import 'package:foda/models/user.dart';
import 'package:foda/repositories/auth_repository.dart';
import 'package:foda/repositories/food_repository.dart';
import 'package:foda/themes/app_theme.dart';
import 'package:foda/views/cart_screen.dart';
import 'package:foda/views/welcome_screen.dart';

/// Displays the food menu fetched asynchronously from [FoodRepository].
class FoodCatalogScreen extends StatefulWidget {
  final User user;
  final FoodRepository foodRepository;
  final AuthRepository authRepository;

  const FoodCatalogScreen({
    super.key,
    required this.user,
    required this.foodRepository,
    required this.authRepository,
  });

  @override
  State<FoodCatalogScreen> createState() => _FoodCatalogScreenState();
}

class _FoodCatalogScreenState extends State<FoodCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<FoodItem> _foods = [];
  String _selectedCategory = 'All';
  bool _isLoading = true;
  bool _isSearching = false;
  String? _errorMessage;
  int _requestId = 0;
  Timer? _searchDebounce;

  static const List<String> _categories = ['All', 'Salads', 'Sides', 'Bowls'];

  @override
  void initState() {
    super.initState();
    _loadFoods();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _executeFoodRequest(
    Future<List<FoodItem>> Function() loader, {
    bool isSearch = false,
  }) async {
    final currentRequestId = ++_requestId;
    setState(() {
      if (isSearch && _foods.isNotEmpty) {
        _isSearching = true;
      } else {
        _isLoading = true;
      }
      _errorMessage = null;
    });

    try {
      final items = await loader();
      if (!mounted || currentRequestId != _requestId) return;
      setState(() {
        _foods = items;
      });
    } catch (error) {
      if (!mounted || currentRequestId != _requestId) return;
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted && currentRequestId == _requestId) {
        setState(() {
          _isLoading = false;
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _loadFoods({bool simulateError = false}) {
    return _executeFoodRequest(
      () => widget.foodRepository.fetchFoods(simulateError: simulateError),
    );
  }

  Future<void> _runSearch(
    String query, {
    bool showFullScreenSpinner = false,
  }) {
    return _executeFoodRequest(
      () => widget.foodRepository.searchFoods(query),
      isSearch: !showFullScreenSpinner,
    );
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _runSearch(query);
    });
  }

  Future<void> _retryLoad() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      return _loadFoods();
    }
    return _runSearch(query, showFullScreenSpinner: true);
  }

  List<FoodItem> get _visibleFoods {
    if (_selectedCategory == 'All') return _foods;
    return _foods
        .where((item) => item.category == _selectedCategory)
        .toList(growable: false);
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CartScreen(user: widget.user),
      ),
    );
  }

  Future<void> _signOut() async {
    await widget.authRepository.logout();
    if (!mounted) return;
    context.read<CartCubit>().clearCart();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => WelcomeScreen(
          foodRepository: widget.foodRepository,
          authRepository: widget.authRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      appbar: AppBar(
        leading: IconButton(
          tooltip: 'Sign Out',
          onPressed: _signOut,
          icon: const Icon(Icons.logout_rounded, color: AppTheme.white),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Aklah Menu'),
            Text(
              'Hello, ${widget.user.name}',
              style: textTheme.bodySmall?.copyWith(color: AppTheme.orange),
            ),
          ],
        ),
        actions: [
          if (kDebugMode)
            IconButton(
              tooltip: 'Simulate fetch error (debug)',
              onPressed:
                  _isLoading ? null : () => _loadFoods(simulateError: true),
              icon: const Icon(
                Icons.bug_report_outlined,
                color: AppTheme.white,
              ),
            ),
          BlocBuilder<CartCubit, CartState>(
            builder: (context, cartState) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Open Cart',
                      onPressed: _openCart,
                      icon: const Icon(
                        Icons.shopping_bag_outlined,
                        color: AppTheme.orange,
                      ),
                    ),
                    if (cartState.totalItems > 0)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.red,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${cartState.totalItems}',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppTheme.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.cardPadding,
                8,
                AppTheme.cardPadding,
                12,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search salads, fries, bowls, or ingredients...',
                  prefixIcon: const Icon(Icons.search, color: AppTheme.orange),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchDebounce?.cancel();
                            _searchController.clear();
                            _runSearch('');
                          },
                          icon: const Icon(Icons.close, color: AppTheme.grey),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 42,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.cardPadding,
                ),
                child: Row(
                  children: _categories.map((category) {
                    final isSelected = _selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(99),
                        onTap: () {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.orange
                                : AppTheme.blackLight,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.orange
                                  : AppTheme.darkBlueLight,
                            ),
                          ),
                          child: Text(
                            category,
                            style: textTheme.bodyMedium?.copyWith(
                              color: isSelected
                                  ? AppTheme.black
                                  : AppTheme.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _buildBody(textTheme),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) {
          if (cartState.totalItems == 0) {
            return const SizedBox.shrink();
          }
          return Container(
            padding: const EdgeInsets.all(AppTheme.cardPadding),
            decoration: const BoxDecoration(
              color: AppTheme.purpleDark,
              border: Border(
                top: BorderSide(color: AppTheme.darkBlueLight),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${cartState.totalItems} item(s) in cart',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppTheme.orange,
                      ),
                    ),
                    Text(
                      '\$${cartState.subtotal.toStringAsFixed(2)}',
                      style: textTheme.titleLarge,
                    ),
                  ],
                ),
                SizedBox(
                  width: 170,
                  child: FodaButton(
                    title: 'View Cart',
                    gradient: const [AppTheme.orangeDark, AppTheme.red],
                    onTap: _openCart,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(TextTheme textTheme) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppTheme.orange),
            SizedBox(height: 14),
            Text('Loading fresh menu...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.cardPadding),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.cardPadding),
            decoration: BoxDecoration(
              color: AppTheme.purpleDark,
              borderRadius: AppTheme.cardRadius,
              border: Border.all(color: AppTheme.red),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppTheme.red,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 180,
                  child: FodaButton(
                    title: 'Retry',
                    gradient: const [AppTheme.orangeDark, AppTheme.red],
                    onTap: _retryLoad,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final items = _visibleFoods;
    if (items.isEmpty) {
      return Column(
        children: [
          if (_isSearching)
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppTheme.orange,
              backgroundColor: AppTheme.darkBlueLight,
            ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    size: 54,
                    color: AppTheme.grey,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No dishes matched your filter.',
                    style: textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        if (_isSearching)
          const LinearProgressIndicator(
            minHeight: 2,
            color: AppTheme.orange,
            backgroundColor: AppTheme.darkBlueLight,
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.cardPadding,
              4,
              AppTheme.cardPadding,
              AppTheme.cardPadding,
            ),
            child: Column(
              children: items
                  .map(
                    (food) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _FoodCard(food: food),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _FoodCard extends StatelessWidget {
  final FoodItem food;

  const _FoodCard({required this.food});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.purpleDark,
        borderRadius: AppTheme.cardRadius,
        border: Border.all(color: AppTheme.darkBlueLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 84,
            height: 84,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.darkBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(
              food.imagePath,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.restaurant_menu_rounded,
                color: AppTheme.orange,
                size: 36,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.darkBlueLight,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        food.category,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppTheme.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (food.isPopular) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: AppTheme.red,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(food.title, style: textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  food.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTheme.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${food.price.toStringAsFixed(2)}',
                      style: textTheme.titleLarge?.copyWith(
                        color: AppTheme.orange,
                      ),
                    ),
                    BlocBuilder<CartCubit, CartState>(
                      builder: (context, cartState) {
                        final quantity = cartState.quantityFor(food.id);
                        if (quantity == 0) {
                          return InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () {
                              context.read<CartCubit>().addToCart(food);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text('${food.title} added to cart'),
                                    duration: const Duration(seconds: 1),
                                    backgroundColor: AppTheme.darkBlue,
                                  ),
                                );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppTheme.orangeDark, AppTheme.red],
                                ),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.add,
                                    size: 16,
                                    color: AppTheme.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Add',
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return Container(
                          decoration: BoxDecoration(
                            color: AppTheme.darkBlue,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: AppTheme.orange),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: () => context
                                    .read<CartCubit>()
                                    .removeFromCart(food),
                                icon: const Icon(
                                  Icons.remove,
                                  size: 16,
                                  color: AppTheme.white,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: Text(
                                  '$quantity',
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: () =>
                                    context.read<CartCubit>().addToCart(food),
                                icon: const Icon(
                                  Icons.add,
                                  size: 16,
                                  color: AppTheme.orange,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
