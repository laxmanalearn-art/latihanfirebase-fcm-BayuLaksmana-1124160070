import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:soal2_profil_app/models/user_profile.dart';

import 'package:soal2_profil_app/widgets/info_tile.dart';
import 'package:soal2_profil_app/models/profile.dart';

import 'about_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  final ValueChanged<ThemeMode> onThemeChanged;

  const ProfilePage({super.key, required this.onThemeChanged, required UserProfile profile});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Profile profile = Profile(
    nama: 'Bayu Laksmana',
    nim: '1124160070',
    kelas: 'TI 24 SE SH',
    prodi: 'Teknik Informatika',
    bio: 'Saya Seorang Mahasiswa Global Institute',
    email: 'baylaxmana@gmail.com',
    phone: '081281152466',
    github: 'laxmanalearn-art',
    photo: 'assets/images/profile.jpg',
  );

  // Status subscription topic
  bool _isTopicSubscribed = false;

  // Fungsi Subscribe / Unsubscribe Topic
  Future<void> _toggleTopicSubscription() async {
    try {
      if (_isTopicSubscribed) {
        // Unsubscribe dari topic kelas
        await FirebaseMessaging.instance.unsubscribeFromTopic('kelas');

        if (!mounted) return;

        setState(() {
          _isTopicSubscribed = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Berhasil unsubscribe dari topic kelas'),
          ),
        );
      } else {
        // Subscribe ke topic kelas
        await FirebaseMessaging.instance.subscribeToTopic('kelas');

        if (!mounted) return;

        setState(() {
          _isTopicSubscribed = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Berhasil subscribe ke topic kelas')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah subscription: $e')),
      );
    }
  }

  // Membuka halaman Edit Profil
  Future<void> _openEditProfile() async {
    final updatedProfile = await Navigator.push<Profile>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(profile: profile),
      ),
    );

    if (!mounted) return;

    if (updatedProfile != null) {
      setState(() {
        profile = updatedProfile;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Mahasiswa'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _openEditProfile,
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Profil',
          ),
        ],
        backgroundColor: Colors.blue.shade700,
      ),

      // DRAWER
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage('assets/images/profile.jpg'),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Bayu Laksmana',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Mahasiswa Teknik Informatika',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Token FCM (opsional)
            // const FcmTokenCard(),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profil Saya'),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About Me'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutPage()),
                );
              },
            ),

            const Divider(),

            // SUBSCRIBE / UNSUBSCRIBE TOPIC
            ListTile(
              leading: Icon(
                _isTopicSubscribed
                    ? Icons.notifications_active
                    : Icons.notifications_off,
                color: _isTopicSubscribed ? Colors.green : Colors.grey,
              ),
              title: Text(
                _isTopicSubscribed ? 'Unsubscribe Topic' : 'Subscribe Topic',
              ),
              subtitle: Text(
                _isTopicSubscribed
                    ? 'Berlangganan topic: kelas'
                    : 'Belum berlangganan topic: kelas',
              ),
              onTap: _toggleTopicSubscription,
            ),

            const Divider(),

            // DARK MODE
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: const Text('Dark Mode'),
              value: Theme.of(context).brightness == Brightness.dark,
              onChanged: (isDark) {
                widget.onThemeChanged(
                  isDark ? ThemeMode.dark : ThemeMode.light,
                );
              },
            ),
          ],
        ),
      ),

      // FLOATING BUTTON
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditProfile,
        icon: const Icon(Icons.edit),
        label: const Text('Edit Profil'),
      ),

      // BODY PROFIL
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 70,
                  backgroundColor: Colors.blue.shade100,
                  backgroundImage: AssetImage(profile.photo),
                ),

                const SizedBox(height: 16),

                Text(
                  profile.nama,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text('NIM : ${profile.nim}'),
                Text('Prodi : ${profile.prodi}'),
                Text('Kelas : ${profile.kelas}'),

                const SizedBox(height: 12),

                Text(profile.bio, textAlign: TextAlign.center),

                const SizedBox(height: 20),

                Card(
                  child: Column(
                    children: [
                      InfoTile(
                        icon: Icons.email_outlined,
                        title: 'E-mail',
                        subtitle: profile.email,
                      ),

                      const Divider(height: 1),

                      InfoTile(
                        icon: Icons.phone,
                        title: 'Phone Number :',
                        subtitle: profile.phone,
                      ),

                      const Divider(height: 1),

                      InfoTile(
                        icon: Icons.code,
                        title: 'Github',
                        subtitle: profile.github,
                      ),

                      const SizedBox(height: 12),
                    ],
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
