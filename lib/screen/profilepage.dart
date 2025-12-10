import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Mengambil user yang sedang login saat ini
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // Controller untuk input text (Nama & No HP)
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  //CREATE & UPDATE (Simpan Data Profil)
  Future<void> _saveProfile() async {
    if (currentUser == null) return;

    try {
      // Simpan ke Firestore di koleksi 'users'
      // SetOptions(merge: true) berguna agar:
      // 1. Jika dokumen belum ada -> Dibuat Baru (Create)
      // 2. Jika dokumen sudah ada -> Hanya update field yang berubah (Update)
      await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).set({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': currentUser!.email,
        'last_updated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        Navigator.pop(context); // Tutup Dialog Form setelah simpan
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil berhasil disimpan!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e'), backgroundColor: Colors.red),
      );
    }
  }


  //DELETE (Hapus Data & Akun Permanen)

  Future<void> _deleteAccount() async {
    if (currentUser == null) return;
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Akun Permanen?'),
        content: const Text(
          'PERINGATAN: Tindakan ini akan menghapus data profil DAN akun login Anda selamanya. Anda tidak bisa membatalkan ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Hapus Akun'),
          ),
        ],
      ),
    ) ?? false; // Default false jika dialog ditutup paksa

    if (confirm) {
      try {
        // Hapus Data Profil di Firestore
        await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).delete();
        //Hapus Akun Autentikasi (Login)
        await currentUser!.delete();
        //Navigasi: Hapus semua history dan kembali ke Login
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Akun Anda telah dihapus.')),
          );
          //RUTE KE MAIN.DART: Kembali ke '/login'
          Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
        }

      } on FirebaseAuthException catch (e) {
        // HANDLE ERROR: Jika user sudah login terlalu lama, Google minta login ulang
        if (e.code == 'requires-recent-login') {
          if (mounted) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Login Ulang Diperlukan'),
                content: const Text(
                  'Demi keamanan, silakan Logout lalu Login kembali sebelum menghapus akun.',
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Oke')),
                ],
              ),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.message}')));
        }
      } catch (e) {
        // Error umum
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
      }
    }
  }
  //Edit
  void _showEditDialog({String? currentName, String? currentPhone}) {
    _nameController.text = currentName ?? '';
    _phoneController.text = currentPhone ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama Lengkap', icon: Icon(Icons.person)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'Nomor HP', icon: Icon(Icons.phone)),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: _saveProfile, // Panggil fungsi simpan
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil Saya"),
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
        actions: [
          // Tombol Logout
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.pop(context); // Kembali ke Home
              }
            },
          ),
        ],
      ),
      // STREAM BUILDER: Mendengarkan perubahan data di Firestore secara Real-time
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(currentUser?.uid).snapshots(),
        builder: (context, snapshot) {
          //Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          //Cek apakah dokumen user ada di Firestore
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.account_circle, size: 80, color: Colors.grey),
                  const SizedBox(height: 20),
                  const Text("Profil belum dilengkapi", style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.edit),
                    label: const Text("Lengkapi Profil Sekarang"),
                    onPressed: () => _showEditDialog(),
                  ),
                ],
              ),
            );
          }

          //Ambil Data dari Snapshot
          var data = snapshot.data!.data() as Map<String, dynamic>;
          String name = data['name'] ?? 'Tanpa Nama';
          String email = data['email'] ?? currentUser?.email ?? '-';
          String phone = data['phone'] ?? '-';

          //Tampilkan UI
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Avatar Inisial Nama
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.red[100],
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                ),
                const SizedBox(height: 30),

                //Kartu Info User
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.person, color: Colors.red),
                          title: const Text("Nama Lengkap"),
                          subtitle: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.email, color: Colors.red),
                          title: const Text("Email"),
                          subtitle: Text(email),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.phone, color: Colors.red),
                          title: const Text("Nomor HP"),
                          subtitle: Text(phone),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                //Tombol Aksi (Edit & Hapus)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.edit),
                        label: const Text("Edit"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[800],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => _showEditDialog(currentName: name, currentPhone: phone),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.delete_forever),
                        label: const Text("Hapus Akun"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: _deleteAccount, // Panggil fungsi hapus
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}