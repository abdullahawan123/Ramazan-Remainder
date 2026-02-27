import 'package:flutter/material.dart';
import '../../domain/entities/user_entity.dart';
import '../widgets/user_list_item.dart';

class UsersView extends StatelessWidget {
  const UsersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Users List',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('This view demonstrates MVVM with Cubit as ViewModel.'),
            const SizedBox(height: 16),
            // TODO: Implement BlocConsumer or BlocBuilder for Cubit
            Expanded(
              child: ListView(
                children: [
                  // Example user items
                  UserListItem(
                    user: UserEntity(id: '1', email: 'user1@example.com', name: 'User One'),
                    onTap: () {
                      // Navigate to user details
                    },
                  ),
                  UserListItem(
                    user: UserEntity(id: '2', email: 'user2@example.com', name: 'User Two'),
                    onTap: () {
                      // Navigate to user details
                    },
                  ),
                  UserListItem(
                    user: UserEntity(id: '3', email: 'user3@example.com', name: 'User Three'),
                    onTap: () {
                      // Navigate to user details
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
