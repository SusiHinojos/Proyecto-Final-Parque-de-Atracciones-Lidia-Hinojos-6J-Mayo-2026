import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/purchase_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/confirm_dialog.dart';

class AdminPurchasesScreen extends StatelessWidget {
  const AdminPurchasesScreen({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'completado':
        return AppTheme.success;
      case 'cancelado':
        return AppTheme.error;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PurchaseProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        title: const Text('Compras',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: provider.isLoading
          ? const LoadingWidget()
          : provider.purchases.isEmpty
              ? const Center(child: Text('No hay compras registradas'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.purchases.length,
                  itemBuilder: (_, i) {
                    final p = provider.purchases[i];
                    final date = (p['date'] as Timestamp?)?.toDate();
                    final items =
                        List<Map<String, dynamic>>.from(p['items'] ?? []);
                    final status = p['status'] ?? 'pendiente';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6)
                        ],
                      ),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        title: Text(
                          p['userName']?.toString().isNotEmpty == true
                              ? p['userName']
                              : 'Usuario: ${p['userId']?.toString().substring(0, 8) ?? ''}...',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (date != null)
                              Text(
                                '${date.day}/${date.month}/${date.year}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _statusColor(status)
                                        .withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    status,
                                    style: TextStyle(
                                        color: _statusColor(status),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '\$${(p['total'] ?? 0).toStringAsFixed(0)} MXN',
                                  style: const TextStyle(
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Artículos:',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 8),
                                ...items.map((item) => Padding(
                                      padding: const EdgeInsets.only(
                                          bottom: 4),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                              '${item['ticketName']} x${item['quantity']}',
                                              style: const TextStyle(
                                                  fontSize: 13)),
                                          Text(
                                              '\$${(item['subtotal'] ?? 0).toStringAsFixed(0)}',
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  color: AppTheme.primary)),
                                        ],
                                      ),
                                    )),
                                const Divider(),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Cambiar estado:',
                                        style: TextStyle(fontSize: 13)),
                                    DropdownButton<String>(
                                      value: status,
                                      underline: const SizedBox(),
                                      items: ['pendiente', 'completado', 'cancelado']
                                          .map((s) => DropdownMenuItem(
                                              value: s,
                                              child: Text(s,
                                                  style: TextStyle(
                                                      color:
                                                          _statusColor(s)))))
                                          .toList(),
                                      onChanged: (newStatus) async {
                                        if (newStatus != null) {
                                          await provider
                                              .updatePurchaseStatus(
                                                  p['id'], newStatus);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    icon: const Icon(Icons.delete_outline,
                                        color: AppTheme.error, size: 18),
                                    label: const Text('Eliminar',
                                        style: TextStyle(
                                            color: AppTheme.error)),
                                    onPressed: () async {
                                      final confirm =
                                          await showDialog<bool>(
                                        context: context,
                                        builder: (_) => const ConfirmDialog(
                                          title: 'Eliminar compra',
                                          content:
                                              '¿Eliminar este registro?',
                                        ),
                                      );
                                      if (confirm == true) {
                                        await provider
                                            .deletePurchase(p['id']);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}