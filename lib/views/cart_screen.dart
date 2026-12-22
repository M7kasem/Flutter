import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:foda/blocs/cart_cubit.dart';
import 'package:foda/blocs/cart_state.dart';
import 'package:foda/components/app_scaffold.dart';
import 'package:foda/components/foda_button.dart';
import 'package:foda/models/cart_item.dart';
import 'package:foda/models/user.dart';
import 'package:foda/themes/app_theme.dart';

/// Displays cart items reactively via [CartCubit] with local order confirmation.
class CartScreen extends StatelessWidget {
  final User user;

  const CartScreen({
    super.key,
    required this.user,
  });

  Future<void> _showOrderConfirmationDialog(
    BuildContext context,
    CartState state,
  ) async {
    final totalFormatted = state.totalCost.toStringAsFixed(2);
    final itemCount = state.totalItems;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: AppTheme.purpleDark,
            shape: RoundedRectangleBorder(borderRadius: AppTheme.cardRadius),
            title: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: AppTheme.orange),
                SizedBox(width: 10),
                Text('Order Confirmed!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Thanks, ${user.name}!'),
                const SizedBox(height: 8),
                Text(
                  'Summary: $itemCount item(s) • Total \$$totalFormatted',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppTheme.orange,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Status: Kitchen has received your order and is preparing it now.',
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  context.read<CartCubit>().clearCart();
                  Navigator.of(dialogContext).pop();
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'Done',
                  style: TextStyle(color: AppTheme.orange),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      appbar: AppBar(
        title: const Text('Your Cart'),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state.items.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'Clear Cart',
                onPressed: () => context.read<CartCubit>().clearCart(),
                icon: const Icon(Icons.delete_sweep_outlined),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state.items.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.cardPadding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.shopping_basket_outlined,
                        size: 92,
                        color: AppTheme.orange,
                      ),
                      const SizedBox(height: AppTheme.cardPadding),
                      Text('Your cart is empty', style: textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text(
                        'Add fresh dishes from the menu to place an order.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppTheme.white.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: AppTheme.cardPadding),
                      SizedBox(
                        width: 200,
                        child: FodaButton(
                          title: 'Browse Menu',
                          gradient: const [AppTheme.orangeDark, AppTheme.red],
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTheme.cardPadding),
                    child: Column(
                      children: state.items
                          .map(
                            (cartItem) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _CartItemTile(item: cartItem),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppTheme.cardPadding),
                  decoration: const BoxDecoration(
                    color: AppTheme.purpleDark,
                    border: Border(
                      top: BorderSide(color: AppTheme.darkBlueLight),
                    ),
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Subtotal',
                        value: '\$${state.subtotal.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 6),
                      _SummaryRow(
                        label: 'Kitchen Delivery',
                        value: '\$${state.deliveryFee.toStringAsFixed(2)}',
                      ),
                      const Divider(
                        color: AppTheme.darkBlueLight,
                        height: 20,
                      ),
                      _SummaryRow(
                        label: 'Total',
                        value: '\$${state.totalCost.toStringAsFixed(2)}',
                        isTotal: true,
                      ),
                      const SizedBox(height: AppTheme.cardPadding),
                      FodaButton(
                        title: 'Confirm Order',
                        gradient: const [AppTheme.orange, AppTheme.red],
                        onTap: () =>
                            _showOrderConfirmationDialog(context, state),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItem item;

  const _CartItemTile({required this.item});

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
        children: [
          Container(
            width: 58,
            height: 58,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.darkBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              item.food.imagePath,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.fastfood_rounded,
                color: AppTheme.orange,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.food.title, style: textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '\$${item.food.price.toStringAsFixed(2)} each • Subtotal \$${item.subtotal.toStringAsFixed(2)}',
                  style: textTheme.bodySmall?.copyWith(color: AppTheme.orange),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () =>
                    context.read<CartCubit>().removeFromCart(item.food),
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: AppTheme.white,
                ),
              ),
              Text(
                '${item.quantity}',
                style: textTheme.titleMedium,
              ),
              IconButton(
                onPressed: () => context.read<CartCubit>().addToCart(item.food),
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: AppTheme.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = isTotal
        ? textTheme.titleLarge?.copyWith(color: AppTheme.orange)
        : textTheme.bodyLarge;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
