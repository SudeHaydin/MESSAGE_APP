import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String text;
  final String sender;
  final DateTime time;

  Message({required this.sender, required this.text, required this.time});

  Map<String, dynamic> toMap() {
    return {
      "text": text,
      "sender": sender,
      // Bu model artık doğrudan sunucu zamanı kullanıyor; toMap çoğunlukla kullanılmıyor
      "time": Timestamp.fromDate(time),
    };
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    final dynamic rawTime = map["time"];
    DateTime parsedTime;
    if (rawTime is Timestamp) {
      parsedTime = rawTime.toDate();
    } else if (rawTime is String && rawTime.isNotEmpty) {
      parsedTime = DateTime.tryParse(rawTime) ?? DateTime.fromMillisecondsSinceEpoch(0);
    } else {
      // Firestore serverTimestamp() henüz yazılırken null dönebilir; en eski zaman ver
      parsedTime = DateTime.fromMillisecondsSinceEpoch(0);
    }

    return Message(
      text: map["text"] ?? "",
      sender: map["sender"] ?? "",
      time: parsedTime,
    );
  }
}
