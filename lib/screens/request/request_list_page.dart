import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'request_detail_page.dart';

/// صفحة تعرض قائمة الطلبات الموجودة فى Firestore. هذه الصفحة
/// تُستخدم كمثال لكيفية قراءة البيانات في الوقت الفعلي وعرضها. في المستقبل
/// يمكن إضافة فلترة حسب الفئة أو الموقع.
class RequestsListPage extends StatelessWidget {
  const RequestsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قائمة الطلبات')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('requests')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('حدث خطأ: ${snapshot.error}'));
          }
          final data = snapshot.data;
          if (data == null || data.docs.isEmpty) {
            return const Center(child: Text('لا توجد طلبات حاليًا'));
          }
          return ListView.builder(
            itemCount: data.docs.length,
            itemBuilder: (context, index) {
              final doc = data.docs[index];
              final title = doc['title'] ?? '';
              final category = doc['category'] ?? '';
              final description = doc['description'] ?? '';
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(title),
                  subtitle: Text('$category\n$description'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RequestDetailPage(request: doc),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}