import 'package:flutter/material.dart';

class UserDetailView extends StatelessWidget {
  final String userId;

  const UserDetailView({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TODO: Implement user details with ViewModel
            const Text(
              'User Details View',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('User ID: $userId'),
            const SizedBox(height: 16),
            const Text(
                'This view will display user details using the MVVM pattern.'),
          ],
        ),
      ),
    );
  }
}
