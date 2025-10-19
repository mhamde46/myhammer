import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
// قم بإزالة الاعتماد على ``flutter_localizations`` إذا كانت لديك مشكلة في العثور على الملف.
// لإضافة دعم الترجمة في المستقبل، تأكد من أن الحزمة موجودة في ``pubspec.yaml`` وقم بإزالة التعليق.
// import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/login_page.dart';

// الدالة الرئيسية للتطبيق. تقوم بتهيئة Firebase قبل تشغيل التطبيق.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

/// واجهة التطبيق الرئيسية
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // اللغة الافتراضية هي العربية. يمكن للمستخدم تغيير اللغة عبر إعدادات التطبيق مستقبلًا.
      locale: const Locale('ar'),
      // ``supportedLocales`` و ``localizationsDelegates`` يجب أن تكون قوائم عادية بدون ``const`` لأن
      // بعض القيم قد يتم تقييمها في وقت التشغيل. يمكن أن تبقى العناصر نفسها ``const``.
      // App language will be Arabic by default. You can add more locales and
      // localization delegates if you include the ``flutter_localizations`` package.
      // supportedLocales: [
      //   const Locale('ar'),
      //   const Locale('en'),
      // ],
      // localizationsDelegates: [
      //   GlobalMaterialLocalizations.delegate,
      //   GlobalWidgetsLocalizations.delegate,
      //   GlobalCupertinoLocalizations.delegate,
      // ],
      theme: ThemeData(
        fontFamily: 'Cairo',
      ),
      // بداية التطبيق من صفحة تسجيل الدخول
      home: LoginPage(),
    );
  }
}