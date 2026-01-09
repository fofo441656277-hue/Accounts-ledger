import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SimpleDrawerScreen extends StatelessWidget {
  const SimpleDrawerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('القائمة الجانبية'),
        backgroundColor: Colors.blue,
      ),
      body: Container(
        color: Colors.grey[100],
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // رأس الصفحة
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.blue,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rahaf ',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Rahaf@gmail.com',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // البطاقة الأولى: الإحصائيات
            _buildStatCard(context),

            const SizedBox(height: 20),

            // القائمة الرئيسية
            _buildListSection(
              title: 'الإعدادات',
              items: [
                _buildListTile(
                  icon: Icons.person,
                  title: 'الملف الشخصي',
                  onTap: () {
                    _showMessage(context, 'الملف الشخصي');
                  },
                ),
                _buildListTile(
                  icon: Icons.settings,
                  title: 'الإعدادات العامة',
                  onTap: () {
                    _showMessage(context, 'الإعدادات العامة');
                  },
                ),
                _buildListTile(
                  icon: Icons.notifications,
                  title: 'الإشعارات',
                  trailing: Switch(
                    value: true,
                    onChanged: (value) {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // القائمة الثانية: المحتوى
            _buildListSection(
              title: 'المحتوى',
              items: [
                _buildListTile(
                  icon: Icons.category,
                  title: 'التصنيفات',
                  onTap: () {
                    _showMessage(context, 'التصنيفات');
                  },
                ),
                _buildListTile(
                  icon: Icons.history,
                  title: 'السجلات القديمة',
                  onTap: () {
                    _showMessage(context, 'السجلات القديمة');
                  },
                ),
                _buildListTile(
                  icon: Icons.backup,
                  title: 'النسخ الاحتياطي',
                  onTap: () {
                    _showMessage(context, 'النسخ الاحتياطي');
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            // القائمة الثالثة: الدعم
            _buildListSection(
              title: 'الدعم',
              items: [
                _buildListTile(
                  icon: Icons.help,
                  title: 'المساعدة',
                  onTap: () {
                    _showMessage(context, 'المساعدة');
                  },
                ),
                _buildListTile(
                  icon: Icons.info,
                  title: 'عن التطبيق',
                  onTap: () {
                    _showAboutDialog(context);
                  },
                ),
                _buildListTile(
                  icon: Icons.star,
                  title: 'تقييم التطبيق',
                  onTap: () {
                    _showMessage(context, 'تقييم التطبيق');
                  },
                ),
              ],
            ),

            const SizedBox(height: 30),

            // زر تسجيل الخروج
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.exit_to_app),
                label: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  _showLogoutDialog(context);
                },
              ),
            ),

            const SizedBox(height: 20),

            // معلومات التطبيق
            Center(
              child: Column(
                children: [
                  Text(
                    'دفتر الحسابات',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    'الإصدار 1.0.0',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // دالة لبناء بطاقة الإحصائيات
  Widget _buildStatCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'إحصائيات سريعة',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                title: 'الدخل',
                value: '5,250',
                color: Colors.green,
                icon: Icons.arrow_upward,
              ),
              _buildStatItem(
                title: 'المصروف',
                value: '3,150',
                color: Colors.red,
                icon: Icons.arrow_downward,
              ),
              _buildStatItem(
                title: 'الرصيد',
                value: '2,100',
                color: Colors.blue,
                icon: Icons.account_balance_wallet,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // دالة لبناء عنصر إحصائي
  Widget _buildStatItem({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  // دالة لبناء قسم من القائمة
  Widget _buildListSection({
    required String title,
    required List<Widget> items,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 15),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...items,
        ],
      ),
    );
  }

  // دالة لبناء عنصر في القائمة
  Widget _buildListTile({
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: Colors.blue,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15),
    );
  }

  // دالة لعرض رسالة
  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم النقر على: $message'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // دالة لعرض نافذة تسجيل الخروج
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            child: const Text('إلغاء'),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text(
              'خروج',
              style: TextStyle(color: Colors.red),
            ),
            onPressed: () {
              Navigator.pop(context);
              _showMessage(context, 'تم تسجيل الخروج');
            },
          ),
        ],
      ),
    );
  }

  // دالة لعرض نافذة عن التطبيق
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('عن التطبيق'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('دفتر الحسابات'),
            SizedBox(height: 10),
            Text('الإصدار: 1.0.0'),
            SizedBox(height: 5),
            Text('التحديث الأخير: 2024'),
            SizedBox(height: 5),
            Text('المطور: فريق دفتر الحسابات'),
            SizedBox(height: 10),
            Text('تطبيق بسيط لإدارة الحسابات الشخصية وتتبع المصروفات.'),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('حسناً'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

