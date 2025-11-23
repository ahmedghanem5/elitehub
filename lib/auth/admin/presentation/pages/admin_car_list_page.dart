import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:carhup/auth/admin/presentation/cubit/admin_car_cubit.dart';
import 'package:carhup/auth/admin/data/repositories/car_repository.dart';
import 'package:carhup/features/user/data/models/car_model.dart';
import 'package:carhup/core/presentation/pages/settings_page.dart';
import 'admin_add_car_page.dart';

class AdminCarListPage extends StatelessWidget {
  const AdminCarListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminCarCubit(CarRepository())..loadCars(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة إدارة العربيات'),
          actions: [
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SettingsPage(isAdmin: true),
                  ),
                );
              },
              icon: const Icon(Icons.settings),
              tooltip: 'الإعدادات',
            ),
            IconButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/userHome');
              },
              icon: const Icon(Icons.home),
              tooltip: "الرجوع لواجهة المستخدم",
            ),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: context.read<AdminCarCubit>(),
                      child: const AdminAddCarPage(),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('إضافة عربية'),
            );
          },
        ),
        body: const _AdminCarBody(),
      ),
    );
  }
}


/// helper لعرض صورة العربية في الليست (Web + Mobile)
Widget buildAdminCarImage(String path) {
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

class _AdminCarBody extends StatelessWidget {
  const _AdminCarBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminCarCubit, AdminCarState>(
      listener: (context, state) {
        if (state is AdminCarError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        if (state is AdminCarLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is AdminCarLoaded) {
          final cars = state.cars;

          final total = cars.length;
          final active = cars.where((c) => c.isActive).length;
          final newCount = cars.where((c) => c.isNew).length;
          final usedCount = total - newCount;

          return Column(
            children: [
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'إجمالي العربيات',
                        value: total.toString(),
                        icon: Icons.directions_car_filled,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        label: 'المفعل',
                        value: active.toString(),
                        icon: Icons.visibility,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'زيرو',
                        value: newCount.toString(),
                        icon: Icons.fiber_new,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        label: 'مستعمل',
                        value: usedCount.toString(),
                        icon: Icons.build,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await context.read<AdminCarCubit>().loadCars();
                  },
                  child: cars.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Text(
                                'لا توجد عربيات مضافة حتى الآن',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
                          itemCount: cars.length,
                          itemBuilder: (context, index) {
                            final car = cars[index];
                            return _AdminCarCard(car: car);
                          },
                        ),
                ),
              ),
            ],
          );
        }

        if (state is AdminCarError) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.grey.shade100;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.deepOrange.withOpacity(0.15),
            child: const Icon(Icons.directions_car, color: Colors.deepOrange),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.grey : Colors.black54,
                fontSize: 12,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          )
        ],
      ),
    );
  }
}

class _AdminCarCard extends StatelessWidget {
  final Car car;

  const _AdminCarCard({required this.car});

  @override
  Widget build(BuildContext context) {
    final hasImage = car.images.isNotEmpty;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.grey.shade100;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة العربية
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
              ),
              child: hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: buildAdminCarImage(car.images.first),
                    )
                  : const Icon(
                      Icons.directions_car,
                      color: Colors.white38,
                      size: 40,
                    ),
            ),
            const SizedBox(width: 12),

            // تفاصيل
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    car.title,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${car.brand} • ${car.model} • ${car.year}',
                    style: TextStyle(
                      color: isDark ? Colors.grey : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${car.price} جـ',
                    style: const TextStyle(
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _StatusChip(
                        label: car.isNew ? 'زيرو' : 'مستعمل',
                        color:
                            car.isNew ? Colors.greenAccent : Colors.blueAccent,
                      ),
                      const SizedBox(width: 8),
                      _StatusChip(
                        label: car.isActive ? 'مفعل' : 'مخفي',
                        color: car.isActive ? Colors.deepOrange : Colors.grey,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // أزرار التعديل والحذف
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: context.read<AdminCarCubit>(),
                          child: AdminAddCarPage(existingCar: car),
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('حذف العربية'),
                        content: const Text(
                            'هل أنت متأكد من حذف هذه العربية؟'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('إلغاء'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('حذف'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      context.read<AdminCarCubit>().deleteCar(car.id);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
