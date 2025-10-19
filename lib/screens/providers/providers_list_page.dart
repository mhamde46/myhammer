import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// صفحة لعرض قائمة الحرفيين المسجلين في التطبيق. يمكن تحسينها لاحقًا
/// بإضافة فلترة حسب التخصص أو المنطقة.
class ProvidersListPage extends StatelessWidget {
  const ProvidersListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قائمة الحرفيين')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('providers')
            .orderBy('ratingAvg', descending: true)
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
            return const Center(child: Text('لا يوجد حرفيون مسجلون'));
          }
          return ListView.builder(
            itemCount: data.docs.length,
            itemBuilder: (context, index) {
              final provider = data.docs[index];
              final name = provider['name'] ?? '';
              final specialty = provider['specialty'] ?? '';
              final ratingAvg = provider['ratingAvg'] ?? 0;
              final reviewCount = provider['reviewCount'] ?? 0;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(name),
                  subtitle: Text('التخصص: $specialty\nالتقييم: $ratingAvg من 5 (عدد التقييمات: $reviewCount)'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}