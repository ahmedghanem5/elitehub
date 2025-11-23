import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

import 'package:carhup/features/user/data/models/car_model.dart';
import 'package:carhup/core/config/app_config.dart';
import 'package:carhup/features/user/presentation/cubit/user_car_cubit.dart';
import 'package:carhup/features/user/data/viewed_cars_storage.dart';

class UserCarDetailsPage extends StatefulWidget {
  final Car car;

  const UserCarDetailsPage({super.key, required this.car});

  @override
  State<UserCarDetailsPage> createState() => _UserCarDetailsPageState();
}

class _UserCarDetailsPageState extends State<UserCarDetailsPage> {
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    // نسجّل العربية في الهستوري أول ما الصفحة تتفتح
    ViewedCarsStorage.add(widget.car.id);
  }

  Future<void> _launchUri(BuildContext context, Uri uri) async {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text('تعذر فتح التطبيق المطلوب'),
        ),
      );
    }
  }

  /// فتح واتساب مع رقم المعرض + رسالة فيها تفاصيل العربية
  Future<void> _openWhatsAppForCar(Car car) async {
    // ننظف الرقم (نشيل أي مسافات أو شرطات)
    final rawPhone = AppConfig.whatsappPhone;
    final phone = rawPhone.replaceAll(RegExp(r'[^0-9+]'), '');

    final message = '''
مرحبا، مهتم بعرض العربية التالية من تطبيق Elite Hub:

${car.brand} ${car.model} موديل ${car.year}
السعر: ${car.price} ج
الحالة: ${car.isNew ? 'زيرو' : 'مستعمل'}
الكيلومتر: ${car.mileage} كم
''';

    final encodedMessage = Uri.encodeComponent(message.trim());

    // لينك رسمي لواتساب يشتغل على أندرويد و iOS و حتى من المتصفح
    final uri = Uri.parse('https://wa.me/$phone?text=$encodedMessage');

    await _launchUri(context, uri);
  }

  Widget _buildImage(String path) {
    if (path.startsWith('http')) {
      return Image.network(path, fit: BoxFit.cover);
    }
    if (kIsWeb) {
      return Image.network(path, fit: BoxFit.cover);
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
    );
  }

  void _openFullScreenImage(String imagePath) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.9),
      builder: (ctx) {
        return GestureDetector(
          onTap: () => Navigator.pop(ctx),
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4,
                  child: _buildImage(imagePath),
                ),
              ),
              Positioned(
                top: 32,
                right: 16,
                child: IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 28,
                  ),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _shareCar(Car car) async {
    String text = '''
عربية ${car.brand} ${car.model} موديل ${car.year}
السعر: ${car.price} جنيه
الحالة: ${car.isNew ? 'زيرو' : 'مستعمل'}
الكيلومتر: ${car.mileage} كم

للتواصل مع المعرض:
اتصال: ${AppConfig.showroomPhone}
واتساب: ${AppConfig.whatsappPhone}
''';

    // لو في صور لينكات http نضيف أول لينك في الرسالة
    final httpImages = car.images.where((p) => p.startsWith('http')).toList();
    if (httpImages.isNotEmpty) {
      text += '\nرابط صورة العربية: ${httpImages.first}';
    }

    if (kIsWeb) {
      await Share.share(text.trim());
      return;
    }

    // نحاول نجيب الصور اللي هي ملفات محلية عشان نشاركها مع التكست
    final filePaths = car.images
        .where((p) => !p.startsWith('http'))
        .where((p) => p.isNotEmpty)
        .toList();

    final xFiles = <XFile>[];
    for (final path in filePaths) {
      final file = File(path);
      if (await file.exists()) {
        xFiles.add(XFile(path, mimeType: 'image/jpeg'));
      }
    }

    if (xFiles.isEmpty) {
      await Share.share(text.trim());
    } else {
      await Share.shareXFiles(
        xFiles,
        text: text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.car;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF121212) : Colors.grey.shade100;
    final cardColor = isDark ? const Color(0xFF1F1F1F) : Colors.white;
    final secondaryTextColor =
        isDark ? Colors.grey : Colors.black54;

    final hasImages = car.images.isNotEmpty;
    final images = hasImages ? car.images : <String>[];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(car.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // سلايدر لعرض كل صور العربية + Hero + onTap للزووم
            if (hasImages)
              Column(
                children: [
                  SizedBox(
                    height: 260,
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: () =>
                          _openFullScreenImage(images[_currentImageIndex]),
                      child: Hero(
                        tag: 'car-image-${car.id}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: PageView.builder(
                            onPageChanged: (i) {
                              setState(() {
                                _currentImageIndex = i;
                              });
                            },
                            itemCount: images.length,
                            itemBuilder: (context, index) {
                              final path = images[index];
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: _buildImage(path),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (images.length > 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        images.length,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: _currentImageIndex == index ? 10 : 6,
                          height: _currentImageIndex == index ? 10 : 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentImageIndex == index
                                ? Colors.deepOrange
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                ],
              )
            else
              Container(
                height: 260,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.directions_car,
                  size: 90,
                  color: Colors.white38,
                ),
              ),

            const SizedBox(height: 16),

            // السعر
            Text(
              '${car.price} جـ',
              style: const TextStyle(
                color: Colors.deepOrange,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // معلومات سريعة في كارت
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _InfoChip(
                        icon: Icons.calendar_today,
                        label: 'الموديل',
                        value: car.year.toString(),
                      ),
                      _InfoChip(
                        icon: Icons.speed,
                        label: 'الكيلومتر',
                        value: '${car.mileage} كم',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _InfoChip(
                        icon: Icons.settings,
                        label: 'الفتيس',
                        value: car.gearType,
                      ),
                      _InfoChip(
                        icon: Icons.local_gas_station,
                        label: 'الوقود',
                        value: car.fuelType,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.directions_car_filled,
                        label: 'الحالة',
                        value: car.isNew ? 'زيرو' : 'مستعمل',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'الوصف',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                car.description.isEmpty
                    ? 'لا يوجد وصف متاح حالياً.'
                    : car.description,
                style: TextStyle(
                  color: secondaryTextColor,
                  height: 1.4,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ===== عربيات مشابهة =====
            BlocBuilder<UserCarCubit, UserCarState>(
              builder: (context, state) {
                if (state is! UserCarLoaded) return const SizedBox.shrink();

                final all = state.allCars;

                final similar = all
                    .where(
                      (c) =>
                          c.id != car.id &&
                          c.brand == car.brand &&
                          c.isNew == car.isNew,
                    )
                    .take(10)
                    .toList();

                if (similar.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'عربيات مشابهة',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 190,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: similar.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final c = similar[index];
                          return _SimilarCarCard(car: c);
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                );
              },
            ),

            // ===== أزرار التواصل + مشاركة =====
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _launchUri(context, AppConfig.callUri),
                    icon: const Icon(Icons.call),
                    label: const Text('اتصال بالمعرض'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openWhatsAppForCar(car),
                    icon: const Icon(Icons.chat),
                    label: const Text('WhatsApp'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareCar(car),
                    icon: const Icon(Icons.share),
                    label: const Text('مشاركة'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.grey.shade200;
    final labelColor =
        isDark ? Colors.grey : Colors.black54;
    final valueColor =
        isDark ? Colors.white : Colors.black87;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.deepOrange),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: TextStyle(color: labelColor, fontSize: 12),
          ),
          Text(
            value,
            style: TextStyle(color: valueColor, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _SimilarCarCard extends StatelessWidget {
  final Car car;

  const _SimilarCarCard({required this.car});

  Widget _buildThumb(String path) {
    if (path.startsWith('http')) {
      return Image.network(path, fit: BoxFit.cover);
    }
    if (kIsWeb) {
      return Image.network(path, fit: BoxFit.cover);
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.grey.shade200;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 250),
            pageBuilder: (_, animation, __) {
              return FadeTransition(
                opacity: animation,
                child: UserCarDetailsPage(car: car),
              );
            },
          ),
        );
      },
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
                color: Colors.grey[800],
              ),
              child: car.images.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                      child: _buildThumb(car.images.first),
                    )
                  : const Icon(
                      Icons.directions_car,
                      color: Colors.white38,
                      size: 40,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    car.brand,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${car.model} • ${car.year}',
                    style: TextStyle(
                      color: isDark ? Colors.grey : Colors.black54,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${car.price} جـ',
                    style: const TextStyle(
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
