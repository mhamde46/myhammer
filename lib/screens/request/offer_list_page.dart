import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'request_detail_page.dart';
import '../chat/chat_page.dart';

/// تعرض هذه الصفحة عروض الأسعار المقدمة لطلب معين. يمكن للعميل قبول عرض
/// واحد، وعندها يُنشأ معرّف للدردشة ويتم تفعيل صفحة الدردشة.
class OfferListPage extends StatelessWidget {
  final DocumentSnapshot<Map<String, dynamic>> request;
  const OfferListPage({super.key, required this.request});

  Future<void> _acceptOffer(DocumentSnapshot<Map<String, dynamic>> offerDoc) async {
    final offerId = offerDoc.id;
    // تحديث حالة العرض
    await offerDoc.reference.update({'status': 'accepted'});
    // تحديث الطلب ليحتوي على معرّف العرض المقبول
    await request.reference.update({'acceptedOfferId': offerId});
  }

  @override
  Widget build(BuildContext context) {
    final requestId = request.id;
    final currentUser = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('العروض المقدمة')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('offers')
            .where('requestId', isEqualTo: requestId)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('خطأ: ${snapshot.error}'));
          }
          final data = snapshot.data;
          if (data == null || data.docs.isEmpty) {
            return const Center(child: Text('لا توجد عروض حالياً'));
          }
          return ListView.builder(
            itemCount: data.docs.length,
            itemBuilder: (context, index) {
              final offerDoc = data.docs[index];
              final offer = offerDoc.data();
              final price = offer['price'] ?? 0;
              final message = offer['message'] ?? '';
              final providerId = offer['providerId'] ?? '';
              final status = offer['status'] ?? 'pending';
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text('السعر: $price'),
                  subtitle: Text(message),
                  trailing: status == 'pending' && request['clientId'] == currentUser?.uid
                      ? ElevatedButton(
                          onPressed: () => _acceptOffer(offerDoc),
                          child: const Text('قبول'),
                        )
                      : status == 'accepted'
                          ? ElevatedButton(
                              onPressed: () {
                                // الانتقال إلى الدردشة
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatPage(chatId: offerDoc.id, request: request),
                                  ),
                                );
                              },
                              child: const Text('الدردشة'),
                            )
                          : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}