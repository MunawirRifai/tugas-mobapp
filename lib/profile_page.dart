import 'package:flutter/material.dart';
import 'package:tubes_mobapp/logout_button.dart';

class ProfilePage extends StatelessWidget {
  final String username;

  const ProfilePage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Profile photo
          const CircleAvatar(
            radius: 60,
            backgroundImage: AssetImage('lib/images/munawir.jpeg'),
          ),

          const SizedBox(height: 20),

          const Text(
            'Munawir Rifai',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          // Username from LoginPage
          Text(
            username,
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: const [
                  ListTile(
                    leading: Icon(Icons.badge),
                    title: Text('NIM'),
                    subtitle: Text('1101223385'),
                  ),
                  Divider(),
                  ListTile(
                    leading: Icon(Icons.sports_esports),
                    title: Text('Hobby'),
                    subtitle: Text(
                      'Programming, 3D Modeling, Machine Learning, Gaming, Fishing',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          // Logout button
          const LogoutButton(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
