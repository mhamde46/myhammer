import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home_page.dart';

/// صفحة تسجيل حساب جديد سواء كعميل أو حرفي.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String role = 'client';
  String? specialty;

  final List<String> specialtiesList = const [
    'نجارة',
    'سباكة',
    'كهرباء',
    'دهان',
    'تنظيف',
  ];

  Future<void> _register() async {
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      final uid = credential.user!.uid;
      // إنشاء مستند المستخدم في مجموعة users
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'name': nameController.text,
        'email': emailController.text,
        'phone': phoneController.text,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      });
      // إذا كان الدور حرفي، إنشاء مستند منفصل في مجموعة providers
      if (role == 'provider') {
        await FirebaseFirestore.instance.collection('providers').doc(uid).set({
          'uid': uid,
          'name': nameController.text,
          'specialty': specialty,
          'phone': phoneController.text,
          'ratingAvg': 0,
          'reviewCount': 0,
        });
      }
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomePage()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل حساب جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'الاسم'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
            ),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'رقم الهاتف'),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'كلمة المرور'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            // اختيار الدور
            DropdownButtonFormField<String>(
              value: role,
              decoration: const InputDecoration(labelText: 'نوع الحساب'),
              items: const [
                DropdownMenuItem(value: 'client', child: Text('عميل')),
                DropdownMenuItem(value: 'provider', child: Text('حرفي')),
              ],
              onChanged: (val) {
                setState(() {
                  role = val ?? 'client';
                });
              },
            ),
            // إذا كان حرفي، اختيار التخصص
            if (role == 'provider')
              DropdownButtonFormField<String>(
                value: specialty,
                decoration: const InputDecoration(labelText: 'التخصص'),
                items: specialtiesList
                    .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e),
                        ))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    specialty = val;
                  });
                },
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _register,
              child: const Text('إنشاء حساب'),
            ),
          ],
        ),
      ),
    );
  }
}