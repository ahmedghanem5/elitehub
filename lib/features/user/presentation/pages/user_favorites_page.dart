import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:carhup/features/user/data/models/car_model.dart';
import 'package:carhup/features/user/presentation/cubit/user_car_cubit.dart';
import 'package:carhup/features/user/presentation/cubit/favorites_cubit.dart';
import 'package:carhup/features/user/presentation/pages/user_car_details_page.dart';

class UserFavoritesPage extends StatelessWidget {
  const UserFavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCarCubit, UserCarState>(
      builder: (context, state) {
        if (state is! UserCarLoaded) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final allCars = state.allCars;
        final favoritesCubit = context.watch<FavoritesCubit>();
        final favCars = favoritesCubit.getFavoriteCars(allCars);

        if (favCars.isEmpty) {
          return const Center(
            child: Text(
              'لا توجد عربيات في المفضلة حتى الآن',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: favCars.length,
          itemBuilder: (context, index) {
            final car = favCars[index];
            return _FavoriteCarCard(car: car);
          },
        );
      },
    );
  }
}

class _FavoriteCarCard extends StatelessWidget {
  final Car car;

  const _FavoriteCarCard({required this.car});

  @override
  Widget build(BuildContext context) {
    final favCubit = context.watch<FavoritesCubit>();
    final isFav = favCubit.isFavorite(car.id);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UserCarDetailsPage(car: car),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1F1F1F),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // صورة
              Container(
                width: 100,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey[800],
                ),
                child: car.images.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(car.images.first),
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(
                        Icons.directions_car,
                        size: 40,
                        color: Colors.white38,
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
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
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
                    const SizedBox(height: 4),
                    Text(
                      '${car.brand} • ${car.year} • ${car.mileage} كم',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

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
        ),
      ),
    );
  }
}
