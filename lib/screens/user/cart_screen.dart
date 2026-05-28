import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/empty_widget.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.read<AuthProvider>();

    return Scaffold(
      appBar: const CustomAppBar(
          title: 'Jardín de las Maravillas', subtitle: 'Carrito'),
      body: cart.isEmpty
          ? const EmptyWidget(
              message: 'Tu carrito está vacío',
              icon: Icons.shopping_cart_outlined)
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppTheme.primary.withOpacity(0.4)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'Carrito',
                                style: TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const Divider(height: 1),
                            ...cart.itemList.map((item) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  child: Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () => cart
                                            .removeFromCart(item.ticket.id),
                                        child: Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: AppTheme.primary,
                                                width: 1.5),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(item.ticket.name,
                                            style: const TextStyle(
                                                fontSize: 14)),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.remove,
                                            size: 18,
                                            color: AppTheme.primary),
                                        onPressed: () =>
                                            cart.decrement(item.ticket.id),
                                      ),
                                      Text('${item.quantity}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
                                      IconButton(
                                        icon: const Icon(Icons.add,
                                            size: 18,
                                            color: AppTheme.primary),
                                        onPressed: () =>
                                            cart.increment(item.ticket.id),
                                      ),
                                    ],
                                  ),
                                )),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total:',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(
                            '\$${cart.total.toStringAsFixed(0)} MXN',
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: cart.isLoading
                      ? const CircularProgressIndicator(
                          color: AppTheme.primary)
                      : ElevatedButton(
                          onPressed: () async {
                            final uid = auth.currentUser?.uid ?? '';
                            final success =
                                await cart.confirmPurchase(uid);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(success
                                    ? '¡Compra realizada con éxito!'
                                    : 'Error al procesar la compra'),
                                backgroundColor: success
                                    ? AppTheme.success
                                    : AppTheme.error,
                              ),
                            );
                          },
                          child: const Text('Confirmar Compra'),
                        ),
                ),
              ],
            ),
    );
  }
}