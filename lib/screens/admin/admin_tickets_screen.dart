import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/ticket_model.dart';
import '../../providers/ticket_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/confirm_dialog.dart';

class AdminTicketsScreen extends StatelessWidget {
  const AdminTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TicketProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        title: const Text('Boletos',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showFormDialog(context, provider, null),
          ),
        ],
      ),
      body: provider.isLoading
          ? const LoadingWidget()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.tickets.length,
              itemBuilder: (_, i) {
                final t = provider.tickets[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 6)
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primary,
                                    fontSize: 15)),
                            const SizedBox(height: 4),
                            Text(
                                '\$${t.price.toStringAsFixed(0)} MXN',
                                style: const TextStyle(
                                    color: AppTheme.textGrey)),
                            const SizedBox(height: 4),
                            Text(
                              t.benefits.take(2).join(' • '),
                              style: const TextStyle(
                                  fontSize: 11, color: AppTheme.textGrey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            color: AppTheme.primary),
                        onPressed: () =>
                            _showFormDialog(context, provider, t),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppTheme.error),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => const ConfirmDialog(
                              title: 'Eliminar boleto',
                              content: '¿Eliminar este boleto?',
                            ),
                          );
                          if (confirm == true) {
                            await provider.deleteTicket(t.id);
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _showFormDialog(
      BuildContext context, TicketProvider provider, TicketModel? ticket) {
    final nameCtrl = TextEditingController(text: ticket?.name ?? '');
    final priceCtrl = TextEditingController(
        text: ticket != null ? ticket.price.toStringAsFixed(0) : '');
    final descCtrl =
        TextEditingController(text: ticket?.description ?? '');
    final benefitsCtrl = TextEditingController(
        text: ticket?.benefits.join('\n') ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          ticket == null ? 'Nuevo Boleto' : 'Editar Boleto',
          style: const TextStyle(
              color: AppTheme.primary, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(hintText: 'Nombre')),
              const SizedBox(height: 10),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(hintText: 'Precio (MXN)'),
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: descCtrl,
                  decoration:
                      const InputDecoration(hintText: 'Descripción')),
              const SizedBox(height: 10),
              TextField(
                controller: benefitsCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Beneficios (uno por línea)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
            onPressed: () async {
              final benefits = benefitsCtrl.text
                  .split('\n')
                  .where((b) => b.trim().isNotEmpty)
                  .toList();
              if (ticket == null) {
                await provider.addTicket(TicketModel(
                  id: '',
                  name: nameCtrl.text.trim(),
                  price: double.tryParse(priceCtrl.text) ?? 0,
                  description: descCtrl.text.trim(),
                  benefits: benefits,
                ));
              } else {
                await provider.updateTicket(ticket.copyWith(
                  name: nameCtrl.text.trim(),
                  price: double.tryParse(priceCtrl.text) ?? ticket.price,
                  description: descCtrl.text.trim(),
                  benefits: benefits,
                ));
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}