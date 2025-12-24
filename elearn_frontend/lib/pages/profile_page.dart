import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_storage.dart';
import '../models/course.dart';
import '../services/course_api.dart';


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? _fullName;
  String? _email;
  String? _role;
  int? _userId;

  late Future<List<Course>> _coursesFuture;

  File? _profileImageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final name = await AuthStorage.getFullName();
    final id = await AuthStorage.getUserId();
    final email = await AuthStorage.getEmail();
    final role = await AuthStorage.getRole();

    if (id == null) {
      setState(() {
        _userId = null;
      });
      return;
    }

    // charger la photo spécifique à cet utilisateur
    final prefs = await SharedPreferences.getInstance();
    final key = 'profile_image_path_$id';
    final savedPath = prefs.getString(key);

    setState(() {
      _fullName = name;
      _userId = id;
      _email = email;
      _role = role;
      if (savedPath != null && savedPath.isNotEmpty) {
        _profileImageFile = File(savedPath);
      }
    });

    _coursesFuture = CourseApi.fetchCourses();
  }

  Future<void> _pickProfileImage() async {
    if (_userId == null) return;

    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final path = pickedFile.path;

      // sauvegarder la photo pour CE userId uniquement
      final prefs = await SharedPreferences.getInstance();
      final key = 'profile_image_path_$_userId';
      await prefs.setString(key, path);

      setState(() {
        _profileImageFile = File(path);
      });

      // plus tard: uploader l'image vers ton backend ici
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF5F6FB),
        foregroundColor: Colors.black,
        title: const Text(
          'Profil',
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: _userId == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Carte profil
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 60,
                                backgroundColor:
                                Colors.blueAccent.withOpacity(0.1),
                                backgroundImage: _profileImageFile != null
                                    ? FileImage(_profileImageFile!)
                                    : null,
                                child: _profileImageFile == null
                                    ? const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.deepPurple,
                                )
                                    : null,
                              ),
                              Positioned(
                                bottom: 4,
                                right: 4,
                                child: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.blueAccent,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    iconSize: 18,
                                    icon: const Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                    ),
                                    onPressed: _pickProfileImage,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _fullName ?? '',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _email ?? '',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _role != null
                                  ? 'Rôle : $_role'
                                  : 'Rôle : STUDENT',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: const [
                                Icon(Icons.star,
                                    color: Colors.amber, size: 18),
                                Icon(Icons.star,
                                    color: Colors.amber, size: 18),
                                Icon(Icons.star,
                                    color: Colors.amber, size: 18),
                                Icon(Icons.star_half,
                                    color: Colors.amber, size: 18),
                                Icon(Icons.star_border,
                                    color: Colors.amber, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  '4.3 / 5',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Mes cours',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: FutureBuilder<List<Course>>(
                    future: _coursesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                              child: CircularProgressIndicator()),
                        );
                      } else if (snapshot.hasError) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text('Erreur: ${snapshot.error}'),
                        );
                      } else {
                        final courses = snapshot.data ?? [];
                        if (courses.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child:
                            Text('Aucun cours suivi pour le moment.'),
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: courses.length,
                          separatorBuilder: (_, __) =>
                          const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final course = courses[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.play_circle_outline,
                                color: Colors.deepPurple,
                              ),
                              title: Text(course.title),
                              subtitle: Text(
                                '${course.category} • ${course.level}',
                              ),
                            );
                          },
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
