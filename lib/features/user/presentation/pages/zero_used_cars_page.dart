import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:carhup/features/user/data/models/car_model.dart';
import 'package:carhup/features/user/presentation/cubit/user_car_cubit.dart';
import 'package:carhup/features/user/presentation/pages/user_car_details_page.dart';

class ZeroUsedCarsPage extends StatelessWidget {
  const ZeroUsedCarsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor =
        isDark ? const Color(0xFF121212) : Colors.grey.shade100;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: const Text('عربيات زيرو / مستعمل'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'زيرو'),
              Tab(text: 'مستعمل'),
            ],
          ),
        ),
        body: BlocBuilder<UserCarCubit, UserCarState>(
          builder: (context, state) {
            if (state is UserCarLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is UserCarError) {
              return Center(
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }
            if (state is! UserCarLoaded) {
              return const SizedBox.shrink();
            }

            final allCars = state.allCars;
            final zeroCars = allCars.where((c) => c.isNew).toList();
            final usedCars = allCars.where((c) => !c.isNew).toList();

            return TabBarView(
              children: [
                _CarListTab(cars: zeroCars, isZero: true),
                _CarListTab(cars: usedCars, isZero: false),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CarListTab extends StatelessWidget {
  final List<Car> cars;
  final bool isZero;

  const _CarListTab({
    required this.cars,
    required this.isZero,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.white;

    if (cars.isEmpty) {
      return Center(
        child: Text(
          isZero ? 'لا توجد عربيات زيرو حالياً' : 'لا توجد عربيات مستعملة حالياً',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
      itemCount: cars.length,
      itemBuilder: (context, index) {
        final car = cars[index];

        // "جديد" بناءً على وقت الإنشاء من الـ id
        bool isRecentlyAdded = false;
        final idMillis = int.tryParse(car.id);
        if (idMillis != null) {
          final createdAt =
              DateTime.fromMillisecondsSinceEpoch(idMillis);
          final diff = DateTime.now().difference(createdAt);
          if (diff.inDays <= 3) {
            isRecentlyAdded = true;
          }
        }

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration:
                    const Duration(milliseconds: 250),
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
                  // صورة + Badge جديد
                  Stack(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.grey[800],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: car.images.isNotEmpty
                            ? ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(12),
                                child: _buildCarImage(
                                  car.images.first,
                                ),
                              )
                            : const Icon(
                                Icons.directions_car,
                                color: Colors.white38,
                                size: 40,
                              ),
                      ),
                      if (isRecentlyAdded)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.greenAccent.shade400,
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'جديد',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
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
                            color: isDark
                                ? Colors.white
                                : Colors.black87,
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
                            color: isDark
                                ? Colors.grey
                                : Colors.black54,
                            fontSize: 12,
                          ),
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
      },
    );
  }
}

Widget _buildCarImage(String path) {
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
