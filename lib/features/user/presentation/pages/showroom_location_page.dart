import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:carhup/core/config/app_config.dart';

class ShowroomLocationPage extends StatelessWidget {
  const ShowroomLocationPage({super.key});

  Future<void> _openMaps(BuildContext context) async {
    final uri = AppConfig.googleMapsUri;

    try {
      bool opened = false;

      // نحاول نفتح بأبلكيشن خارجي (Maps / أي برنامج يفتح اللينك)
      if (await canLaunchUrl(uri)) {
        opened = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      }

      // لو فشل، نجرب نسيبه للنظام يفتحه (غالباً هيبقى المتصفح)
      if (!opened) {
        final fallbackOpened = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );

        if (!fallbackOpened) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تعذر فتح موقع المعرض على هذا الجهاز'),
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حصل خطأ أثناء فتح الموقع: $e'),
        ),
      );
    }
  }

  Future<void> _openPhone(BuildContext context) async {
    final uri = AppConfig.callUri;
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذر فتح تطبيق الاتصال'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حصل خطأ أثناء فتح الاتصال'),
        ),
      );
    }
  }

  Future<void> _openWhatsapp(BuildContext context) async {
    final uri = AppConfig.whatsappUri;
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذر فتح WhatsApp'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حصل خطأ أثناء فتح WhatsApp'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor =
        isDark ? const Color(0xFF121212) : Colors.grey.shade100;
    final cardColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.white;
    final textColor =
        isDark ? Colors.white : Colors.black87;
    final subTextColor =
        isDark ? Colors.grey : Colors.black54;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('موقع المعرض'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.deepOrange,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConfig.showroomName,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppConfig.showroomAddress,
                            style: TextStyle(
                              color: subTextColor,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () => _openMaps(context),
                            icon: const Icon(Icons.map),
                            label: const Text('فتح موقع المعرض'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              color: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'التواصل مع المعرض',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openPhone(context),
                            icon: const Icon(Icons.call),
                            label: const Text('اتصال'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openWhatsapp(context),
                            icon: const Icon(Icons.chat),
                            label: const Text('WhatsApp'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
