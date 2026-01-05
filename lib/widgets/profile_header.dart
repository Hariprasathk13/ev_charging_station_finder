import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final String email;

  const ProfileHeader({required this.email});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          radius: 28,
          child: Icon(Icons.person, size: 32),
        ),
        title: Text(
          email,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text('EV App User'),
      ),
    );
  }
}
