import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/ticket_model.dart';
import '../../providers/cart_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_app_bar.dart';

class TicketDetailScreen extends StatelessWidget {
  final TicketModel ticket;
  const TicketDetailScreen({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
          title: 'Jardín de las Maravillas',
          subtitle: 'Detalle de boleto',
          showBack: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05), blurRadius: 10)
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.name,
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...ticket.benefits.map(
                    (b) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(
                            b.toLowerCase().contains('no incluye')
                                ? Icons.circle
                                : Icons.circle,
                            size: 8,
                            color: b.toLowerCase().contains('no incluye')
                                ? AppTheme.error
                                : AppTheme.textGrey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              b,
                              style: TextStyle(
                                color: b.toLowerCase().contains('no incluye')
                                    ? AppTheme.error
                                    : AppTheme.textGrey,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 24),
                  Text(
                    '\$${ticket.price.toStringAsFixed(0)} MXN',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                context.read<CartProvider>().addToCart(ticket);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${ticket.name} agregado al carrito'),
                    backgroundColor: AppTheme.success,
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text('AGREGAR AL CARRITO'),
            ),
          ],
        ),
      ),
    );
  }
}