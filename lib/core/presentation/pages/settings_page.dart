import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:carhup/core/config/app_config.dart';
import 'package:carhup/core/theme/theme_cubit.dart';

class SettingsPage extends StatefulWidget {
  /// لو true → الأدمن يقدر يغيّر أرقام التواصل
  /// لو false → اليوزر يشوف بس المظهر + عن التطبيق
  final bool isAdmin;

  const SettingsPage({super.key, this.isAdmin = false});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;

  @override
  void initState() {
    super.initState();
    _phoneController =
        TextEditingController(text: AppConfig.showroomPhone);
    _whatsappController =
        TextEditingController(text: AppConfig.whatsappPhone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  String _normalizePhone(String input) {
    return input.replaceAll(RegExp(r'[^0-9]'), '');
  }

  void _saveContact() {
    final phone = _normalizePhone(_phoneController.text.trim());
    final whatsapp = _normalizePhone(_whatsappController.text.trim());

    if (phone.isEmpty || whatsapp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('من فضلك أدخل رقم التليفون و رقم الواتساب'),
        ),
      );
      return;
    }

    AppConfig.updateShowroomPhone(phone);
    AppConfig.updateWhatsappPhone(whatsapp);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حفظ بيانات التواصل بنجاح'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final primaryTextColor = isDark ? Colors.white : Colors.black87;
    final secondaryTextColor = isDark ? Colors.grey : Colors.black54;
    final cardColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.grey.shade100;

    final themeCubit = context.watch<ThemeCubit>();
    final isDarkMode = themeCubit.state == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ====== بيانات التواصل (أدمن فقط) ======
          if (widget.isAdmin) ...[
            Text(
              'بيانات التواصل',
              style: TextStyle(
                color: primaryTextColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم تليفون المعرض',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _whatsappController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم الواتساب',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveContact,
                      child: const Text('حفظ بيانات التواصل'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // ====== المظهر ======
          Text(
            'المظهر',
            style: TextStyle(
              color: primaryTextColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SwitchListTile(
              title: Text(
                'الوضع الليلي',
                style: TextStyle(color: primaryTextColor),
              ),
              value: isDarkMode,
              onChanged: (value) {
                themeCubit
                    .setTheme(value ? ThemeMode.dark : ThemeMode.light);
              },
            ),
          ),

          const SizedBox(height: 24),

          // ====== عن التطبيق ======
          Text(
            'عن التطبيق',
            style: TextStyle(
              color: primaryTextColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.directions_car,
                    color: Colors.deepOrange,
                  ),
                  title: Text(
                    'CarHub',
                    style: TextStyle(color: primaryTextColor),
                  ),
                  subtitle: Text(
                    'تطبيق لعرض وبيع العربيات',
                    style: TextStyle(color: secondaryTextColor),
                  ),
                ),
                Divider(color: secondaryTextColor),
                ListTile(
                  leading: const Icon(
                    Icons.info_outline,
                    color: Colors.deepOrange,
                  ),
                  title: Text(
                    'الإصدار',
                    style: TextStyle(color: primaryTextColor),
                  ),
                  subtitle: Text(
                    '1.0.0',
                    style: TextStyle(color: secondaryTextColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
