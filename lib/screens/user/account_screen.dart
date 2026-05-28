import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_app_bar.dart';
import '../welcome_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _nameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _photoCtrl = TextEditingController();
  bool _editing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _nameCtrl.text = user.name;
      _lastNameCtrl.text = user.lastName;
      _phoneCtrl.text = user.phone;
      _photoCtrl.text = user.photoUrl;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _photoCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    await context.read<AuthProvider>().updateProfile(
          name: _nameCtrl.text.trim(),
          lastName: _lastNameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          photoUrl: _photoCtrl.text.trim(),
        );
    setState(() => _editing = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Perfil actualizado'),
            backgroundColor: AppTheme.success),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      appBar: CustomAppBar(
        title: '${user?.name ?? ''} ${user?.lastName ?? ''}',
        subtitle: 'Jardín de las Maravillas',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              'Tu cuenta',
              style: TextStyle(
                color: AppTheme.primary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: (user?.photoUrl.isNotEmpty ?? false)
                  ? NetworkImage(user!.photoUrl)
                  : null,
              child: (user?.photoUrl.isEmpty ?? true)
                  ? const Icon(Icons.person, size: 50, color: Colors.grey)
                  : null,
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => setState(() => _editing = !_editing),
              child: Text(
                _editing ? 'Cancelar edición' : '¿Deseas editar alguno?',
                style: const TextStyle(
                    color: AppTheme.primary, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 24),
            if (_editing) ...[
              _EditField(label: 'Nombre(s)', controller: _nameCtrl),
              _EditField(label: 'Apellido(s)', controller: _lastNameCtrl),
              _EditField(label: 'Teléfono', controller: _phoneCtrl),
              _EditField(
                  label: 'URL foto de perfil', controller: _photoCtrl),
              const SizedBox(height: 16),
              auth.isLoading
                  ? const CircularProgressIndicator(color: AppTheme.primary)
                  : ElevatedButton(
                      onPressed: _saveChanges,
                      child: const Text('GUARDAR CAMBIOS'),
                    ),
            ] else ...[
              _InfoTile(label: 'Usuario', value: '${user?.name} ${user?.lastName}'),
              _InfoTile(label: 'Correo', value: user?.email ?? ''),
              _InfoTile(label: 'Teléfono', value: user?.phone ?? ''),
              _InfoTile(label: 'Fecha de nacimiento', value: user?.birthDate ?? ''),
            ],
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary),
              onPressed: () async {
                await context.read<AuthProvider>().signOut();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                  (_) => false,
                );
              },
              child: const Text('CERRAR SESIÓN'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppTheme.textGrey, fontSize: 11)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 14)),
        ],
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  const _EditField({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(hintText: label),
      ),
    );
  }
}