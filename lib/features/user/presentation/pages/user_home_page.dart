import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:carhup/features/user/data/models/car_model.dart';
import 'package:carhup/features/user/presentation/cubit/user_car_cubit.dart';
import 'package:carhup/features/user/presentation/pages/user_car_details_page.dart';
import 'package:carhup/features/user/presentation/cubit/favorites_cubit.dart';
import 'package:carhup/features/user/presentation/pages/user_favorites_page.dart';
import 'package:carhup/features/user/presentation/pages/zero_used_cars_page.dart';
import 'package:carhup/features/user/presentation/pages/recently_viewed_page.dart';
import 'package:carhup/features/user/presentation/pages/showroom_location_page.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentIndex == 0 ? 'Elite Hub' : 'المفضلة',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // على صفحة الرئيسية: أيقونة واحدة تفتح كل الاختصارات
          if (_currentIndex == 0)
            IconButton(
              icon: const Icon(Icons.more_vert),
              tooltip: 'المزيد',
              onPressed: () => _showQuickActionsSheet(context),
            )
          // على صفحة المفضلة: نرجّع زر الإعدادات القديم بس
          else
            IconButton(
              onPressed: () {
                Navigator.pushNamed(context, '/settings');
              },
              icon: const Icon(Icons.settings),
              tooltip: 'الإعدادات',
            ),

          // دخول الأدمن زي ما هو
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/adminLogin');
            },
            icon: const Icon(Icons.lock_outline),
            tooltip: 'دخول الأدمن',
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _currentIndex == 0
            ? const _HomeBody(key: ValueKey('home'))
            : const UserFavoritesPage(key: ValueKey('fav')),
      ),
      bottomNavigationBar: _AnimatedBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        isDark: isDark,
      ),
    );
  }

  /// الشيت اللي بيطلع من تحت وبيعرض كل الأوامر بالطول
  void _showQuickActionsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F1F1F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'القائمة السريعة',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // الإعدادات
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.white),
                title: const Text(
                  'الإعدادات',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, '/settings');
                },
              ),

              // موقع المعرض
              ListTile(
                leading: const Icon(Icons.location_on_outlined,
                    color: Colors.white),
                title: const Text(
                  'موقع المعرض',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ShowroomLocationPage(),
                    ),
                  );
                },
              ),

              // آخر العربيات اللي شوفتها
              ListTile(
                leading: const Icon(Icons.history, color: Colors.white),
                title: const Text(
                  'آخر العربيات اللي شوفتها',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RecentlyViewedPage(),
                    ),
                  );
                },
              ),

              // زيرو / مستعمل
              ListTile(
                leading: const Icon(Icons.directions_car_filled,
                    color: Colors.white),
                title: const Text(
                  'زيرو / مستعمل',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ZeroUsedCarsPage(),
                    ),
                  );
                },
              ),

              // فلترة متقدمة
              ListTile(
                leading: const Icon(Icons.filter_alt_outlined,
                    color: Colors.white),
                title: const Text(
                  'فلترة متقدمة',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showAdvancedFilterSheet(context);
                },
              ),

              // ترتيب
              ListTile(
                leading: const Icon(Icons.sort, color: Colors.white),
                title: const Text(
                  'ترتيب العربيات',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showSortBottomSheet(context);
                },
              ),

              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F1F1F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return BlocBuilder<UserCarCubit, UserCarState>(
          builder: (context, state) {
            UserCarSort currentSort = UserCarSort.none;
            if (state is UserCarLoaded) {
              currentSort = state.sortOption;
            }

            Widget buildTile(String title, UserCarSort sort) {
              final selected = sort == currentSort;
              return ListTile(
                title: Text(
                  title,
                  style: TextStyle(
                    color: selected ? Colors.deepOrange : Colors.white,
                  ),
                ),
                trailing: selected
                    ? const Icon(Icons.check, color: Colors.deepOrange)
                    : null,
                onTap: () {
                  context.read<UserCarCubit>().applySort(sort);
                  Navigator.pop(context);
                },
              );
            }

            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'ترتيب العربيات حسب',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  buildTile('بدون ترتيب', UserCarSort.none),
                  buildTile('السعر: من الأقل للأعلى', UserCarSort.priceAsc),
                  buildTile('السعر: من الأعلى للأقل', UserCarSort.priceDesc),
                  buildTile('الأحدث أولاً (الموديل)', UserCarSort.yearDesc),
                  buildTile('أقل كيلومتر أولاً', UserCarSort.mileageAsc),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAdvancedFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F1F1F),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return BlocBuilder<UserCarCubit, UserCarState>(
          builder: (context, state) {
            if (state is! UserCarLoaded || state.allCars.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'لا توجد بيانات كافية للفلترة',
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            final s = state;
            final cars = s.allCars;

            int minPrice = cars.map((c) => c.price).reduce(min);
            int maxPrice = cars.map((c) => c.price).reduce(max);
            int minMileage = cars.map((c) => c.mileage).reduce(min);
            int maxMileage = cars.map((c) => c.mileage).reduce(max);
            int minYear = cars.map((c) => c.year).reduce(min);
            int maxYear = cars.map((c) => c.year).reduce(max);

            double priceStart =
                (s.minPriceFilter ?? minPrice).toDouble();
            double priceEnd =
                (s.maxPriceFilter ?? maxPrice).toDouble();

            double mileageStart =
                (s.minMileageFilter ?? minMileage).toDouble();
            double mileageEnd =
                (s.maxMileageFilter ?? maxMileage).toDouble();

            double yearStart =
                (s.minYearFilter ?? minYear).toDouble();
            double yearEnd =
                (s.maxYearFilter ?? maxYear).toDouble();

            return StatefulBuilder(
              builder: (context, setModalState) {
                return SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'فلترة متقدمة',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // السعر
                          const Text(
                            'السعر (جنيه)',
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${priceStart.toInt()} جـ  -  ${priceEnd.toInt()} جـ',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          RangeSlider(
                            values: RangeValues(priceStart, priceEnd),
                            min: minPrice.toDouble(),
                            max: maxPrice.toDouble(),
                            divisions:
                                max(1, (maxPrice - minPrice) ~/ 10),
                            labels: RangeLabels(
                              priceStart.toInt().toString(),
                              priceEnd.toInt().toString(),
                            ),
                            onChanged: (v) {
                              setModalState(() {
                                priceStart = v.start;
                                priceEnd = v.end;
                              });
                            },
                          ),
                          const SizedBox(height: 16),

                          // الكيلومتر
                          const Text(
                            'الكيلومتر',
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${mileageStart.toInt()} كم  -  ${mileageEnd.toInt()} كم',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          RangeSlider(
                            values:
                                RangeValues(mileageStart, mileageEnd),
                            min: minMileage.toDouble(),
                            max: maxMileage.toDouble(),
                            divisions: max(
                                1, (maxMileage - minMileage) ~/ 1000),
                            labels: RangeLabels(
                              mileageStart.toInt().toString(),
                              mileageEnd.toInt().toString(),
                            ),
                            onChanged: (v) {
                              setModalState(() {
                                mileageStart = v.start;
                                mileageEnd = v.end;
                              });
                            },
                          ),
                          const SizedBox(height: 16),

                          // سنة الموديل
                          const Text(
                            'سنة الموديل',
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${yearStart.toInt()}  -  ${yearEnd.toInt()}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          RangeSlider(
                            values: RangeValues(yearStart, yearEnd),
                            min: minYear.toDouble(),
                            max: maxYear.toDouble(),
                            divisions:
                                max(1, (maxYear - minYear)),
                            labels: RangeLabels(
                              yearStart.toInt().toString(),
                              yearEnd.toInt().toString(),
                            ),
                            onChanged: (v) {
                              setModalState(() {
                                yearStart = v.start;
                                yearEnd = v.end;
                              });
                            },
                          ),
                          const SizedBox(height: 24),

                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    context
                                        .read<UserCarCubit>()
                                        .setAdvancedFilters(
                                          minPrice: priceStart.toInt(),
                                          maxPrice: priceEnd.toInt(),
                                          minMileage:
                                              mileageStart.toInt(),
                                          maxMileage:
                                              mileageEnd.toInt(),
                                          minYear: yearStart.toInt(),
                                          maxYear: yearEnd.toInt(),
                                        );
                                    Navigator.pop(context);
                                  },
                                  child: const Text('تطبيق الفلتر'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () {
                                  context
                                      .read<UserCarCubit>()
                                      .clearAdvancedFilters();
                                  Navigator.pop(context);
                                },
                                child: const Text(
                                  'مسح الفلتر',
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

/// helper لعرض صورة العربية بطريقة تدعم Web / Mobile
Widget buildCarListImage(String path) {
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
    cacheWidth: 800, // عشان مايضربش من الصور الكبيرة
    errorBuilder: (_, __, ___) => const Icon(
      Icons.broken_image,
      color: Colors.white38,
    ),
  );
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final searchFillColor =
        isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade200;

    return Column(
      children: [
        // Search
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: BlocBuilder<UserCarCubit, UserCarState>(
            builder: (context, state) {
              String currentQuery = '';
              if (state is UserCarLoaded) currentQuery = state.searchQuery;

              return TextField(
                onChanged: (value) =>
                    context.read<UserCarCubit>().applySearch(value),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: searchFillColor,
                  hintText: "ابحث عن عربية...",
                  hintStyle: const TextStyle(color: Colors.grey),
                  prefixIcon:
                      const Icon(Icons.search, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              );
            },
          ),
        ),

        // Brand filter chips (ديناميكي من الداتا)
        SizedBox(
          height: 40,
          child: BlocBuilder<UserCarCubit, UserCarState>(
            builder: (context, state) {
              String selectedBrand = 'الكل';
              List<String> brands = ['الكل'];

              if (state is UserCarLoaded) {
                selectedBrand = state.brandFilter ?? 'الكل';

                final uniqueBrands = state.allCars
                    .map((c) => c.brand.trim())
                    .where((b) => b.isNotEmpty)
                    .toSet()
                    .toList()
                  ..sort();

                brands = ['الكل', ...uniqueBrands];
              }

              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  final brand = brands[index];
                  final isSelected = brand == selectedBrand;
                  return ChoiceChip(
                    label: Text(brand),
                    selected: isSelected,
                    onSelected: (_) => context
                        .read<UserCarCubit>()
                        .applyBrandFilter(brand == 'الكل' ? null : brand),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: brands.length,
              );
            },
          ),
        ),

        const SizedBox(height: 8),

        // Condition filter chips (الكل / زيرو / مستعمل)
        SizedBox(
          height: 36,
          child: BlocBuilder<UserCarCubit, UserCarState>(
            builder: (context, state) {
              bool? selectedCondition;
              if (state is UserCarLoaded) {
                selectedCondition = state.conditionFilter;
              }

              final options = [
                {'label': 'الكل', 'value': null},
                {'label': 'زيرو', 'value': true},
                {'label': 'مستعمل', 'value': false},
              ];

              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  final option = options[index];
                  final label = option['label'] as String;
                  final value = option['value'] as bool?;
                  final bool isSelected = value == selectedCondition ||
                      (value == null && selectedCondition == null);

                  return ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    onSelected: (_) => context
                        .read<UserCarCubit>()
                        .applyConditionFilter(value),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: options.length,
              );
            },
          ),
        ),

        const SizedBox(height: 8),

        // Car list
        Expanded(
          child: BlocBuilder<UserCarCubit, UserCarState>(
            builder: (context, state) {
              if (state is UserCarLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is UserCarError) {
                return Center(
                  child: Text(
                    state.message,
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              } else if (state is UserCarLoaded) {
                final cars = state.cars;
                if (cars.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا توجد عربيات مطابقة لبحثك',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  itemCount: cars.length,
                  itemBuilder: (context, index) {
                    final car = cars[index];
                    return _CarCard(car: car);
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }
}

class _CarCard extends StatelessWidget {
  final Car car;
  const _CarCard({required this.car});

  @override
  Widget build(BuildContext context) {
    final favCubit = context.watch<FavoritesCubit>();
    final isFav = favCubit.isFavorite(car.id);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.grey.shade100;

    // Badge "جديد" بناءً على وقت الإنشاء من الـ id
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
            transitionDuration: const Duration(milliseconds: 280),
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
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // صورة العربية + Hero + Badge جديد
              Stack(
                children: [
                  Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey[800],
                    ),
                    child: car.images.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Hero(
                              tag: 'car-image-${car.id}',
                              child: buildCarListImage(
                                car.images.first,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.directions_car,
                            size: 80,
                            color: Colors.white38,
                          ),
                  ),
                  if (isRecentlyAdded)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.shade400,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'جديد',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // النصوص
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          car.title,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${car.price} جـ',
                          style: const TextStyle(
                            color: Colors.deepOrange,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${car.brand} • ${car.year} • ${car.mileage} كم',
                          style: TextStyle(
                            color: isDark ? Colors.grey : Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // زرار المفضلة
                  IconButton(
                    onPressed: () =>
                        context.read<FavoritesCubit>().toggleFavorite(car),
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom Bar مخصص مع أنيميشن ناعم
class _AnimatedBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDark;

  const _AnimatedBottomNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.white;
    final shadowColor =
        isDark ? Colors.black.withOpacity(0.6) : Colors.black12;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          _NavItem(
            icon: Icons.home_outlined,
            label: 'الرئيسية',
            index: 0,
            isSelected: currentIndex == 0,
            onTap: onTap,
          ),
          const SizedBox(width: 8),
          _NavItem(
            icon: Icons.favorite_border,
            label: 'المفضلة',
            index: 1,
            isSelected: currentIndex == 1,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final bool isSelected;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          height: 46,
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.deepOrange.withOpacity(0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 220),
                child: Icon(
                  icon,
                  size: 22,
                  color: isSelected ? Colors.deepOrange : Colors.grey,
                ),
              ),
              const SizedBox(width: 6),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: isSelected ? 1 : 0.0,
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.deepOrange,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
