import 'package:flutter/material.dart';
// استخدمنا مسارات نسبية لتجنب الاعتماد على اسم الحزمة في الواردات. هذه الملفات موجودة داخل
// مجلد ``screens`` نفسه، لذلك يمكن استيرادها نسبياً. إذا قمت بتغيير اسم التطبيق
// أو نقل الملفات، فتأكد من تحديث هذه المسارات وفقاً للهيكل الجديد.
import 'request/create_request_page.dart';
import 'request/request_list_page.dart';
import 'providers/providers_list_page.dart';

/// الصفحة الرئيسية تضم شريط تنقل سفلي للتنقل بين عدة صفحات مثل
/// الطلبات والملف الشخصي. حالياً تحتوي على ثلاث صفحات: قائمة الطلبات،
/// إنشاء طلب جديد، والإعدادات (كحاجز لمزايا إضافية مستقبلية).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  final List<Widget> _pages = [
    const RequestsListPage(),
    const CreateRequestPage(),
    const ProvidersListPage(),
    const SettingsPlaceholderPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'الطلبات',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'طلب جديد',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'الحرفيون',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

/// صفحة إعدادات افتراضية يمكن استبدالها لاحقاً بشاشة الملف الشخصي أو الإعدادات.
class SettingsPlaceholderPage extends StatelessWidget {
  const SettingsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'صفحة الإعدادات قيد التطوير',
          style: TextStyle(fontSize: 20),
          textDirection: TextDirection.rtl,
        ),
      ),
    );
  }
}