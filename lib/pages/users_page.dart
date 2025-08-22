import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'chat_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  Future<void> deleteUser(String userId) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).delete();
    } catch (e) {
      print("Kullanici silinirken hata: $e");
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Kullanicilar", selectionColor: Colors.blueGrey,),
        backgroundColor: const Color.fromARGB(131, 161, 161, 123)
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final userDoc = users[index];
              final userId = userDoc.id;
              final userData = userDoc.data() as Map<String, dynamic>;

              // Kendini listeleme
              if (userId == currentUser?.uid) return const SizedBox();

              final displayName = (userData['username'] != null && userData['username'].toString().isNotEmpty)
                  ? userData['username']
                  : (userData['email'] ?? "İsimsiz Kullanıcı");

              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(displayName),
                subtitle: Text(userData['email'] ?? "E-posta yok"),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Kullanıcıyı sil?'),
                        content: Text('$displayName kullanıcısını silmek istediğinize emin misiniz?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hayır')),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Evet')),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      try {
                        await deleteUser(userId);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('$displayName silindi.')),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Silme işlemi başarısız: $e')),
                        );
                      }
                    }
                  },
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatPage(
                        receiverId: userId,
                        receiverEmail: userData['email'] ?? "",
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
