import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Model data sederhana
class NewsItem {
  final String title;
  final String category;
  final String imageUrl;
  final String date;
  final String content;

  NewsItem({
    required this.title,
    required this.category,
    required this.imageUrl,
    required this.date,
    required this.content,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Dummy Data Berita
  final List<NewsItem> newsList = [
    NewsItem(
      title: "Timnas Indonesia Siap Hadapi Laga Final Malam Ini",
      category: "OLAHRAGA",
      date: "06 Des 2025",
      imageUrl: "https://images.unsplash.com/photo-1489944440615-453fc2b6a9a9?auto=format&fit=crop&w=800&q=80",
      content: "Timnas Indonesia telah melakukan persiapan matang untuk menghadapi laga final malam ini. Pelatih Shin Tae-yong optimis anak asuhnya dapat memberikan performa terbaik...",
    ),
    NewsItem(
      title: "Harga Bahan Pokok Mulai Stabil Jelang Akhir Tahun",
      category: "EKONOMI",
      date: "05 Des 2025",
      imageUrl: "https://images.unsplash.com/photo-1542838132-92c53300491e?q=80&w=600&auto=format&fit=crop",
      content: "Kementerian Perdagangan melaporkan bahwa harga bahan pokok di pasar tradisional mulai stabil. Operasi pasar yang gencar dilakukan terbukti efektif...",
    ),
    NewsItem(
      title: "Teknologi AI Terbaru Membantu Petani Meningkatkan Panen",
      category: "TEKNOLOGI",
      date: "04 Des 2025",
      imageUrl: "https://images.unsplash.com/photo-1620712943543-bcc4688e7485?q=80&w=600&auto=format&fit=crop",
      content: "Penerapan Artificial Intelligence di bidang pertanian semakin masif. Sensor tanah dan drone pemantau kini dapat dikendalikan otomatis untuk hasil maksimal...",
    ),
  ];

  //Fungsi Memunculkan Popup Berita (Hanya jika Login) ---
  void _showNewsPopup(BuildContext context, NewsItem news) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          insetPadding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar Header Popup
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    child: Image.network(
                      news.imageUrl,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ],
              ),
              // Konten Berita
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              news.category,
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text(news.date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        news.title,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.2),
                      ),
                      const SizedBox(height: 15),
                      const Divider(),
                      const SizedBox(height: 15),
                      Text(
                        news.content,
                        style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  //Dialog Peringatan Jika Belum Login ---
  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Akses Terbatas"),
        content: const Text("Maaf, Anda harus login terlebih dahulu untuk membaca berita lengkap."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context); // Tutup dialog
              Navigator.pushNamed(context, '/login');
            },
            child: const Text("Login Sekarang"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Berita Terkini"),
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
        actions: [
          //StreamBuilder untuk memantau status Login secara Real-time
          StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              //Jika Loading
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(); // Tampilan kosong saat loading
              }

              // JIKA SUDAH LOGIN Icon Profil (Menuju Route '/profile')
              if (snapshot.hasData) {
                return IconButton(
                  tooltip: "Profil Saya",
                  icon: const Icon(Icons.account_circle, size: 28),
                  onPressed: () => Navigator.pushNamed(context, '/profile'),
                );
              }

              // JIKA BELUM LOGIN Icon Login (Menuju Route '/login')
              return IconButton(
                tooltip: "Login",
                icon: const Icon(Icons.login),
                onPressed: () => Navigator.pushNamed(context, '/login'),
              );
            },
          )
        ],
      ),
      backgroundColor: Colors.grey[100],
      body: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: newsList.length,
        itemBuilder: (context, index) {
          final news = newsList[index];

          return GestureDetector(
            onTap: () {
              // CEK STATUS LOGIN SEBELUM MEMBUKA BERITA
              final user = FirebaseAuth.instance.currentUser;

              if (user != null) {
                // User Login: Buka Popup
                _showNewsPopup(context, news);
              } else {
                // User Tamu: Tampilkan Dialog Login
                _showLoginRequiredDialog();
              }
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: NetworkImage(news.imageUrl),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 5, offset: const Offset(0, 3)),
                ],
              ),
              child: Stack(
                children: [
                  // Gradient Overlay
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                        stops: const [0.5, 1.0],
                      ),
                    ),
                  ),
                  // Kategori Tag
                  Positioned(
                    top: 15,
                    right: 15,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        news.category,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ),
                  //Judul & Info
                  Positioned(
                    bottom: 15,
                    left: 15,
                    right: 15,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          news.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.access_time, color: Colors.white70, size: 14),
                            const SizedBox(width: 5),
                            Text(news.date, style: const TextStyle(color: Colors.white70, fontSize: 12)),

                            const Spacer(),

                            //Indikator Gembok (Tampil jika belum login)
                            StreamBuilder<User?>(
                              stream: FirebaseAuth.instance.authStateChanges(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return const Icon(Icons.lock, color: Colors.white70, size: 16);
                                }
                                return const SizedBox.shrink();
                              },
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}