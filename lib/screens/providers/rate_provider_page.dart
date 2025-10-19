import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// صفحة تسمح للعميل بتقييم الحرفي بعد إتمام الخدمة.
class RateProviderPage extends StatefulWidget {
  final String providerId;
  const RateProviderPage({super.key, required this.providerId});

  @override
  State<RateProviderPage> createState() => _RateProviderPageState();
}

class _RateProviderPageState extends State<RateProviderPage> {
  double _rating = 3;
  final TextEditingController _commentController = TextEditingController();

  Future<void> _submitRating() async {
    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance.collection('reviews').add({
      'clientId': user?.uid,
      'providerId': widget.providerId,
      'rating': _rating,
      'comment': _commentController.text,
      'createdAt': FieldValue.serverTimestamp(),
    });
    // تحديث متوسط التقييم وعدد التقييمات للحرفي (تبسيط)
    final providerRef = FirebaseFirestore.instance.collection('providers').doc(widget.providerId);
    FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(providerRef);
      final data = snapshot.data() ?? {};
      final currentAvg = (data['ratingAvg'] ?? 0).toDouble();
      final count = (data['reviewCount'] ?? 0).toInt();
      final newAvg = ((currentAvg * count) + _rating) / (count + 1);
      transaction.update(providerRef, {
        'ratingAvg': newAvg,
        'reviewCount': count + 1,
      });
    });
    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شكراً لتقييمك')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تقييم الحرفي')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('اختر تقييمك:'),
            Slider(
              min: 1,
              max: 5,
              divisions: 4,
              label: _rating.toString(),
              value: _rating,
              onChanged: (val) {
                setState(() {
                  _rating = val;
                });
              },
            ),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(labelText: 'تعليق'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _submitRating,
              child: const Text('إرسال التقييم'),
            ),
          ],
        ),
      ),
    );
  }
}