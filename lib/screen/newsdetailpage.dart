import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NewsDetailPage extends StatefulWidget {
  // Constructor kosong karena data diambil dari settings arguments
  const NewsDetailPage({super.key});

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  final TextEditingController _commentController = TextEditingController();

  // Variabel untuk menampung data yang dikirim dari Home
  String newsTitle = "";
  String newsContent = "";

  // Mengambil argument saat halaman dibangun
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    newsTitle = args['title'];
    newsContent = args['content'];
  }

  Future<void> _sendComment() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _commentController.text.trim().isEmpty) return;

    var userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    String name = userDoc.exists ? userDoc['name'] : 'User';

    await FirebaseFirestore.instance.collection('comments').add({
      'news_title': newsTitle,
      'user_name': name,
      'content': _commentController.text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
    });

    _commentController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = FirebaseAuth.instance.currentUser != null;

    return Scaffold(
      appBar: AppBar(title: const Text("Baca Berita")),
      body: Column(
        children: [
          // KONTEN
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(newsTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const Divider(),
                  Text(newsContent, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
          const Divider(thickness: 4),

          // KOMENTAR
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            child: Align(alignment: Alignment.centerLeft, child: Text("Komentar Pembaca:", style: TextStyle(fontWeight: FontWeight.bold))),
          ),
          Expanded(
            flex: 1,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('comments')
                  .where('news_title', isEqualTo: newsTitle)
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                var docs = snapshot.data!.docs;
                if (docs.isEmpty) return const Center(child: Text("Belum ada komentar."));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index].data() as Map<String, dynamic>;
                    return ListTile(
                      leading: CircleAvatar(child: Text(data['user_name'][0])),
                      title: Text(data['user_name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(data['content']),
                    );
                  },
                );
              },
            ),
          ),

          // INPUT
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.grey[100],
            child: isLoggedIn
                ? Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(hintText: "Tulis komentar...", border: OutlineInputBorder()),
                  ),
                ),
                IconButton(icon: const Icon(Icons.send, color: Colors.blue), onPressed: _sendComment)
              ],
            )
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.lock),
                label: const Text("Login untuk ikut berkomentar"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                onPressed: () {
                  // Push ke login, lalu refresh halaman ini saat kembali
                  Navigator.pushNamed(context, '/login').then((_) => setState(() {}));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}