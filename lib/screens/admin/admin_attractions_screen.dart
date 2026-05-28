import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/attraction_model.dart';
import '../../providers/attraction_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/confirm_dialog.dart';

class AdminAttractionsScreen extends StatelessWidget {
  const AdminAttractionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AttractionProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        title: const Text('Atracciones',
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
              itemCount: provider.attractions.length,
              itemBuilder: (_, i) {
                final a = provider.attractions[i];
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
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedNetworkImage(
                        imageUrl: a.imageUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                    title: Text(a.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.category,
                            style: TextStyle(
                                color: AppTheme.primary, fontSize: 12)),
                        Row(
                          children: [
                            Icon(
                              a.active
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              size: 14,
                              color: a.active
                                  ? AppTheme.success
                                  : AppTheme.error,
                            ),
                            const SizedBox(width: 4),
                            Text(a.active ? 'Activa' : 'Inactiva',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: a.active
                                        ? AppTheme.success
                                        : AppTheme.error)),
                          ],
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            a.active
                                ? Icons.toggle_on
                                : Icons.toggle_off,
                            color: a.active
                                ? AppTheme.success
                                : Colors.grey,
                            size: 28,
                          ),
                          onPressed: () =>
                              provider.toggleActive(a),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined,
                              color: AppTheme.primary, size: 20),
                          onPressed: () =>
                              _showFormDialog(context, provider, a),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AppTheme.error, size: 20),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (_) => const ConfirmDialog(
                                title: 'Eliminar atracción',
                                content:
                                    '¿Eliminar esta atracción?',
                              ),
                            );
                            if (confirm == true) {
                              await provider.deleteAttraction(a.id);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showFormDialog(BuildContext context, AttractionProvider provider,
      AttractionModel? attraction) {
    final nameCtrl =
        TextEditingController(text: attraction?.name ?? '');
    final descCtrl =
        TextEditingController(text: attraction?.description ?? '');
    final imageCtrl =
        TextEditingController(text: attraction?.imageUrl ?? '');
    String category = attraction?.category ?? 'VIP';
    bool active = attraction?.active ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            attraction == null ? 'Nueva Atracción' : 'Editar Atracción',
            style: const TextStyle(
                color: AppTheme.primary, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(hintText: 'Nombre')),
                const SizedBox(height: 10),
                TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(hintText: 'Descripción')),
                const SizedBox(height: 10),
                TextField(
                    controller: imageCtrl,
                    decoration:
                        const InputDecoration(hintText: 'URL de imagen')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration:
                      const InputDecoration(hintText: 'Categoría'),
                  items: const [
                    DropdownMenuItem(value: 'VIP', child: Text('VIP')),
                    DropdownMenuItem(
                        value: 'Básica', child: Text('Básica')),
                  ],
                  onChanged: (v) => setState(() => category = v!),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  title: const Text('Activa'),
                  value: active,
                  activeColor: AppTheme.primary,
                  onChanged: (v) => setState(() => active = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(80, 40)),
              onPressed: () async {
                if (attraction == null) {
                  await provider.addAttraction(AttractionModel(
                    id: '',
                    name: nameCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    imageUrl: imageCtrl.text.trim(),
                    category: category,
                    active: active,
                  ));
                } else {
                  await provider.updateAttraction(attraction.copyWith(
                    name: nameCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    imageUrl: imageCtrl.text.trim(),
                    category: category,
                    active: active,
                  ));
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}