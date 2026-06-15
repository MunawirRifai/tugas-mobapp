import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tubes_mobapp/logout_button.dart';

class ProfilePage extends StatefulWidget {
  final String username;

  const ProfilePage({super.key, required this.username});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? _currentUser;
  Map<String, dynamic>? _userProfile;
  File? _avatarFile;
  final _secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      _currentUser = Supabase.instance.client.auth.currentUser;
      if (_currentUser != null) {
        final avatarPath = await _secureStorage.read(key: 'avatar_path_${_currentUser!.id}');
        if (avatarPath != null) {
          final file = File(avatarPath);
          if (await file.exists()) {
            if (mounted) {
              setState(() {
                _avatarFile = file;
              });
            }
          }
        }

        final response = await Supabase.instance.client
            .from('user_profiles')
            .select()
            .eq('user_id', _currentUser!.id)
            .maybeSingle();
        if (response != null && mounted) {
          setState(() {
            _userProfile = response;
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 85,
      );
      if (pickedFile != null && _currentUser != null) {
        final file = File(pickedFile.path);
        setState(() {
          _avatarFile = file;
        });
        await _secureStorage.write(
          key: 'avatar_path_${_currentUser!.id}',
          value: pickedFile.path,
        );
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih gambar: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String displayName = _userProfile?['full_name'] ?? 'User Name';
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Profile photo
          Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.grey.shade200,
                backgroundImage: _avatarFile != null ? FileImage(_avatarFile!) : null,
                child: _avatarFile == null
                    ? Icon(Icons.person, size: 60, color: Colors.grey.shade400)
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  onTap: _pickImage,
                  child: const CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.blueAccent,
                    child: Icon(
                      Icons.camera_alt,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            displayName,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          // Username
          Text(
            widget.username,
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.email),
                    title: const Text('Email'),
                    subtitle: Text(_currentUser?.email ?? widget.username),
                  ),
                  if (_userProfile?['username'] != null) ...[
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.alternate_email),
                      title: const Text('Username'),
                      subtitle: Text('@${_userProfile!['username']}'),
                    ),
                  ],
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
