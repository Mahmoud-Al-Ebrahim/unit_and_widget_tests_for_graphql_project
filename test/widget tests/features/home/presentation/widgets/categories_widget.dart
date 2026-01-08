import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhost_graphql/features/home/application/home_state.dart';
import 'package:nhost_graphql/features/home/application/home_viewmodel.dart';
import 'package:nhost_graphql/features/home/data/models/categories_response_model.dart';

import '../../../../widget_keys.dart';

class CategoriesWidget extends StatelessWidget {
  const CategoriesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final homeState = ref.watch(homeProvider);

        print(homeState.categories);
        print(homeState.getCategoriesStatus);

        if ((homeState.getCategoriesStatus == GetCategoriesStatus.loading &&
                homeState.categories.isEmpty) ||
            homeState.categoriesTransaction == CategoriesTransaction.loading) {
          return const Center(
            child: CircularProgressIndicator.adaptive(
              key: Key(WidgetsKey.getCategoriesLoadingKey),
            ),
          );
        } else if (homeState.getCategoriesStatus ==
                GetCategoriesStatus.failure ||
            homeState.categoriesTransaction == CategoriesTransaction.failure) {
          return Center(
              child: Text(homeState.errorMessage));
        }
        final categories = [
          Category(id: "unspecified", title: "unspecified"),
          ...homeState.categories,
        ];
        return SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];

              return Container(
                width: 150,
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Category title
                    Text(
                      category.title!,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    // Buttons row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Edit button
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {},
                        ),

                        // Delete button
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
