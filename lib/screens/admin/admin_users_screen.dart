import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/database_service.dart';

/// Screen manajemen pengguna: lihat semua user, toggle admin, hapus user.
class AdminUsersScreen extends StatelessWidget {
  final String currentAdminId;

  const AdminUsersScreen({super.key, required this.currentAdminId});

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService();

    Future<void> toggleAdmin(UserModel user) async {
      final newStatus = !user.isAdmin;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(newStatus ? 'Jadikan Admin?' : 'Cabut Akses Admin?'),
          content: Text(
            newStatus
                ? '${user.name} akan mendapat akses admin.'
                : '${user.name} akan kehilangan akses admin.',
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal')),
            ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Ya, Lanjutkan')),
          ],
        ),
      );
      if (confirm == true) {
        await db.setUserAdmin(user.id, newStatus);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(newStatus
                ? '${user.name} sekarang Admin'
                : '${user.name} akses admin dicabut'),
          ));
        }
      }
    }

    Future<void> deleteUser(UserModel user) async {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Hapus Pengguna'),
          content: Text('Hapus akun ${user.name}? Tindakan ini tidak bisa dibatalkan.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal')),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus', style: TextStyle(color: Colors.red))),
          ],
        ),
      );
      if (confirm == true) {
        await db.deleteUser(user.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Akun ${user.name} dihapus')));
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Pengguna'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: db.getAllUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(child: Text('Belum ada pengguna'));
          }

          // Urutkan: admin dulu, lalu alphabetical
          users.sort((a, b) {
            if (a.isAdmin == b.isAdmin) return a.name.compareTo(b.name);
            return a.isAdmin ? -1 : 1;
          });

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            itemBuilder: (context, i) {
              final user = users[i];
              final isSelf = user.id == currentAdminId;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        user.isAdmin ? Colors.indigo.shade100 : Colors.teal.shade100,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: TextStyle(
                        color: user.isAdmin ? Colors.indigo : Colors.teal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Text(user.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (user.isAdmin) ...[
                        const SizedBox(width: 6),
                        Chip(
                          label: const Text('Admin',
                              style: TextStyle(fontSize: 10, color: Colors.white)),
                          backgroundColor: Colors.indigo,
                          padding: EdgeInsets.zero,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                      if (isSelf) ...[
                        const SizedBox(width: 6),
                        const Text('(Kamu)',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ],
                  ),
                  subtitle: Text('NIM: ${user.nim}'),
                  trailing: isSelf
                      ? null // Tidak bisa ubah/hapus diri sendiri
                      : PopupMenuButton<String>(
                          onSelected: (val) {
                            if (val == 'toggle') toggleAdmin(user);
                            if (val == 'delete') deleteUser(user);
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'toggle',
                              child: Row(
                                children: [
                                  Icon(
                                    user.isAdmin
                                        ? Icons.person_remove
                                        : Icons.admin_panel_settings,
                                    color: user.isAdmin ? Colors.orange : Colors.indigo,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(user.isAdmin
                                      ? 'Cabut Admin'
                                      : 'Jadikan Admin'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red, size: 18),
                                  SizedBox(width: 8),
                                  Text('Hapus Akun',
                                      style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
