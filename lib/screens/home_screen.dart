import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/user.dart';
import 'edit_user_screen.dart';
import 'user_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<User> users = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final data = await DatabaseHelper.instance.getAllUsers();
    setState(() => users = data);
  }

  Future<void> _confirmDelete(User user) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Delete User"),
          content: Text("Are you sure to delete ${user.firstName}?"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete")),
          ],
        ));
    if (confirm == true) {
      await DatabaseHelper.instance.deleteUser(user.id!);
      _loadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Users")),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
              context, MaterialPageRoute(builder: (_) => const EditUserScreen()));
          if (result == true) _loadUsers();
        },
      ),
      body: users.isEmpty
          ? const Center(child: Text("No users found"))
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return UserCard(
            user: user,
            onEdit: () async {
              final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditUserScreen(user: user)));
              if (result == true) _loadUsers();
            },
            onDelete: () => _confirmDelete(user),
          );
        },
      ),
    );
  }
}
