import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

 
  String getChatId(String userId1, String userId2) {
    return userId1.compareTo(userId2) <= 0
        ? '${userId1}_$userId2'
        : '${userId2}_$userId1';
  }

 
  Future<void> createOrUpdateUser({
    required String userId,
    required String email,
    String? username,
  }) async {
    final userDoc = _db.collection('users').doc(userId);

    await userDoc.set({
      'email': email,
      'username': username ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)); 
  }


  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final chatId = getChatId(senderId, receiverId);

    
    final messageData = {
      'text': text,
      'sender': senderId,
      'time': FieldValue.serverTimestamp(), // 🔹 sunucu zamanı
    };

    
    await _db
        .collection("chats")
        .doc(chatId)
        .collection("messages")
        .add(messageData);

    await _db.collection("chats").doc(chatId).set({
      'users': [senderId, receiverId],
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(), 
    }, SetOptions(merge: true));
  }

 
  Stream<List<Message>> getMessages(String chatId) {
    return _db
        .collection("chats")
        .doc(chatId)
        .collection("messages")
        .orderBy("time", descending: false)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Message.fromMap(doc.data())).toList());
  }


  Stream<QuerySnapshot> getUsers() {
    return _db.collection("users").snapshots();
  }


  Stream<QuerySnapshot> getUserChats(String userId) {
    return _db
        .collection("chats")
        .where("users", arrayContains: userId)
        .orderBy("lastMessageTime", descending: true)
        .snapshots();
  }
}
