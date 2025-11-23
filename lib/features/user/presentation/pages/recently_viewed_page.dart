import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:carhup/features/user/data/models/car_model.dart';
import 'package:carhup/features/user/presentation/cubit/user_car_cubit.dart';
import 'package:carhup/features/user/presentation/pages/user_car_details_page.dart';
import 'package:carhup/features/user/data/viewed_cars_storage.dart';

class RecentlyViewedPage extends StatelessWidget {
  const RecentlyViewedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF121212) : Colors.grey.shade100;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('آخر العربيات اللي شوفتها'),
      ),
      body: BlocBuilder<UserCarCubit, UserCarState>(
        builder: (context, state) {
          if (state is! UserCarLoaded) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final allCars = state.allCars;
          final Map<String, Car> carMap = {
            for (final c in allCars) c.id: c,
          };

          return FutureBuilder<List<String>>(
            future: ViewedCarsStorage.load(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    'لسه مفيش عربيات في الهستوري',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              }

              final ids = snapshot.data!;
              final viewedCars = <Car>[];

              for (final id in ids) {
                final c = carMap[id];
                if (c != null) viewedCars.add(c);
              }

              if (viewedCars.isEmpty) {
                return Center(
                  child: Text(
                    'العربيات دي مش موجودة دلوقتي في الداتا',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                itemCount: viewedCars.length,
                itemBuilder: (context, index) {
                  final car = viewedCars[index];
                  return _HistoryCarCard(car: car);
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _HistoryCarCard extends StatelessWidget {
  final Car car;

  const _HistoryCarCard({required this.car});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.white;
    final textColor =
        isDark ? Colors.white : Colors.black87;
    final subTextColor =
        isDark ? Colors.grey : Colors.black54;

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
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // صورة آمنة (ما تضربش error حتى لو كبيرة)
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: car.images.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _buildSafeImage(car.images.first),
                      )
                    : const Icon(
                        Icons.directions_car,
                        color: Colors.white38,
                        size: 40,
                      ),
              ),
              const SizedBox(width: 12),

              // نصوص
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      car.title,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${car.brand} • ${car.model} • ${car.year}',
                      style: TextStyle(
                        color: subTextColor,
                        fontSize: 12,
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
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildSafeImage(String path) {
  if (path.startsWith('http')) {
    return Image.network(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(
        Icons.broken_image,
        color: Colors.white38,
      ),
    );
  }

  if (kIsWeb) {
    return Image.network(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(
        Icons.broken_image,
        color: Colors.white38,
      ),
    );
  }

  final file = File(path);
  return Image.file(
    file,
    fit: BoxFit.cover,
    // نقلل الريزوليوشن اللي بيتفك عشان مشاكل حجم الصورة
    cacheWidth: 800,
    errorBuilder: (_, __, ___) => const Icon(
      Icons.broken_image,
      color: Colors.white38,
    ),
  );
}
