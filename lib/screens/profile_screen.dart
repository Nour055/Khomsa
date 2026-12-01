import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../providers/khomsa_store_scope.dart';
import 'auth_screen.dart';
import 'artisan_dashboard_screen.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = KhomsaStoreScope.of(context);
    final user = store.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: user == null
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.account_circle_outlined,
                        size: 68,
                        color: AppColors.olive,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Ton espace Khomsa',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Crée un compte visiteur pour commander, ou un compte artisan pour publier tes créations.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AuthScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.login_rounded),
                        label: const Text('Connexion / inscription'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline_rounded),
                        ),
                        title: Text(
                          user['fullName'] as String? ?? 'Membre Khomsa',
                        ),
                        subtitle: Text(user['email'] as String? ?? ''),
                        trailing: IconButton(
                          tooltip: 'Modifier mon profil',
                          onPressed: () => _editProfile(context, store),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: Text(
                          store.isArtisan
                              ? 'Mes articles et mes commandes'
                              : 'Historique des commandes',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => store.isArtisan
                                ? const ArtisanDashboardScreen()
                                : const OrdersScreen(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        store.isArtisan ? 'Rôle : Artisan' : 'Rôle : Visiteur',
                        style: const TextStyle(color: AppColors.mutedInk),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await store.signOut();
                      },
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Se déconnecter'),
                    ),
                    if (store.syncMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Synchronisation : ${store.syncMessage}',
                        style: const TextStyle(color: AppColors.mutedInk),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _editProfile(BuildContext context, dynamic store) async {
    final user = store.currentUser as Map<String, dynamic>;
    final name = TextEditingController(text: user['fullName'] as String? ?? '');
    final phone = TextEditingController(text: user['phone'] as String? ?? '');
    final formKey = GlobalKey<FormState>();
    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Modifier mon profil'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nom complet'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Indique ton nom.'
                    : null,
              ),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Téléphone (facultatif)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, formKey.currentState!.validate()),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (save == true && context.mounted) {
      try {
        await store.updateProfile(
          fullName: name.text.trim(),
          phone: phone.text.trim(),
        );
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error.toString())));
        }
      }
    }
    name.dispose();
    phone.dispose();
  }
}
