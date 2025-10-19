import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'offer_list_page.dart';

/// صفحة تفاصيل الطلب تعرض تفاصيل الطلب وتتيح للحرفي تقديم عرض
/// إذا كان المستخدم الحالي حرفيًا. تعتمد على وثيقة الطلب التي يتم تمريرها.
class RequestDetailPage extends StatelessWidget {
  final DocumentSnapshot<Map<String, dynamic>> request;
  const RequestDetailPage({super.key, required this.request});

  // لا حاجة لتعريف isProvider هنا؛ سيتم التحقق من الدور في build باستخدام FutureBuilder.

  void _showOfferDialog(BuildContext context) {
    final priceController = TextEditingController();
    final messageController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تقديم عرض'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'السعر'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: messageController,
                decoration: const InputDecoration(labelText: 'رسالة للحرفي'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () async {
                final price = priceController.text;
                final message = messageController.text;
                final providerId = FirebaseAuth.instance.currentUser!.uid;
                // إنشاء مستند العرض في مجموعة offers
                await FirebaseFirestore.instance.collection('offers').add({
                  'requestId': request.id,
                  'providerId': providerId,
                  'price': double.tryParse(price) ?? 0.0,
                  'message': message,
                  'status': 'pending',
                  'createdAt': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم إرسال العرض')),
                );
              },
              child: const Text('إرسال'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = request.data() ?? {};
    final title = data['title'] ?? '';
    final description = data['description'] ?? '';
    final category = data['category'] ?? '';
    return Scaffold(
      appBar: AppBar(title: Text('تفاصيل الطلب')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('العنوان: $title', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            Text('الفئة: $category'),
            const SizedBox(height: 8),
            Text('الوصف: $description'),
            const Spacer(),
            // التحقق من دور المستخدم لعرض زر تقديم العرض
            Builder(builder: (context) {
              final currentUser = FirebaseAuth.instance.currentUser;
              if (currentUser == null) {
                return const SizedBox.shrink();
              }
              return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(currentUser.uid)
                    .snapshots(),
                builder: (context, userSnap) {
                  if (!userSnap.hasData || userSnap.data == null) {
                    return const SizedBox.shrink();
                  }
                  final userData = userSnap.data!.data() ?? {};
                  final role = userData['role'] ?? 'client';
                  if (role == 'provider') {
                    return ElevatedButton(
                      onPressed: () => _showOfferDialog(context),
                      child: const Text('تقديم عرض'),
                    );
                  }
                  return const SizedBox.shrink();
                },
              );
            }),
            // إذا كان المستخدم هو صاحب الطلب، إظهار زر لعرض العروض المقدمة
            if (data['clientId'] == FirebaseAuth.instance.currentUser?.uid)
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OfferListPage(request: request),
                    ),
                  );
                },
                child: const Text('عرض العروض'),
              ),
          ],
        ),
      ),
    );
  }
}