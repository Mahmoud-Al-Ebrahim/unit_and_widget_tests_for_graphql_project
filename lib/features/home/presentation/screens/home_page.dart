import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:nhost_graphql/core/models/pagination_model.dart';

import 'package:nhost_graphql/core/storage/prefs_repository.dart';
import 'package:nhost_graphql/features/home/application/home_state.dart';

import '../../application/home_viewmodel.dart';
import '../../data/models/categories_response_model.dart';
import '../../data/models/notes_response_model.dart';

class HomePage extends ConsumerWidget {
  HomePage({super.key});

  final ValueNotifier<String> currentCategory = ValueNotifier("unspecified");

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Category"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: "Title"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text("Add"),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      ref
          .read(homeProvider.notifier)
          .addCategory(result, GetIt.I<PrefsRepository>().userId!);
    }
  }

  void onEditCategory(
    Category category,
    BuildContext context,
    WidgetRef ref,
  ) async {
    final controller = TextEditingController(text: category.title);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Category"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: "Title"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text("Edit"),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      ref.read(homeProvider.notifier).editCategory(result, category.id!);
    }
  }

  void onDeleteCategory(String id, BuildContext context, WidgetRef ref) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Are You Sure You Want to Delete? "),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("NO"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, "true"),
            child: const Text("YES"),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      ref.read(homeProvider.notifier).deleteCategory(id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: Icon(Icons.add),
      ),
      body: Column(
        children: [
          Consumer(
            builder: (context, ref, child) {
              final homeState = ref.watch(homeProvider);
              if ((homeState.getCategoriesStatus ==
                          GetCategoriesStatus.loading &&
                      homeState.categories.isEmpty) ||
                  homeState.categoriesTransaction ==
                      CategoriesTransaction.loading) {
                return const Center(
                  child: CircularProgressIndicator.adaptive(),
                );
              } else if (homeState.getCategoriesStatus ==
                      GetCategoriesStatus.failure ||
                  homeState.categoriesTransaction ==
                      CategoriesTransaction.failure) {
                return Center(child: Text(homeState.errorMessage));
              }
              final categories = [
                Category(id: "unspecified", title: "unspecified"),
                ...homeState.categories,
              ];
              return ValueListenableBuilder(
                valueListenable: currentCategory,
                builder: (context, id, child) {
                  return SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];

                        return InkWell(
                          onTap: () {
                            currentCategory.value = category.id!;
                            if(homeState.notesOfCategory[category.id!] == null) {
                              ref
                                  .read(homeProvider.notifier)
                                  .getNotes(categoryId: category.id!);
                            }
                          },
                          child: Container(
                            width: 150,
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: category.id == id
                                  ? Colors.green.shade100
                                  : Colors.blue.shade100,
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    // Edit button
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.blue,
                                      ),
                                      onPressed: () {
                                        onEditCategory(
                                          category,
                                          context,
                                          ref,
                                        ); // <-- your edit handler
                                      },
                                    ),

                                    // Delete button
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        onDeleteCategory(
                                          category.id!,
                                          context,
                                          ref,
                                        ); // <-- your delete handler
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
          Consumer(
            builder: (context, ref, child) {
              String key = currentCategory.value;
              final homeState = ref.watch(homeProvider);
              log(homeState.notesOfCategory[key].toString());
              if (homeState.notesOfCategory[key] == null ||
                  (homeState.notesOfCategory[key]!.isLoading &&
                      homeState.notesOfCategory[key]!.items.isEmpty) ||
                  homeState.notesTransaction == NotesTransaction.loading) {
                return const Center(
                  child: CircularProgressIndicator.adaptive(),
                );
              } else if (homeState.notesOfCategory[key]!.isFailure ||
                  homeState.notesTransaction == NotesTransaction.failure) {
                return Center(child: Text(homeState.errorMessage));
              }
              return ValueListenableBuilder(
                valueListenable: currentCategory,
                builder: (context, id, child) {
                  final filteredNotes =
                      homeState.notesOfCategory[id]?.items ?? [];
                  log('counttt ${filteredNotes.length}');
                  return NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (scrollInfo.metrics.pixels >=
                          (0.7 * scrollInfo.metrics.maxScrollExtent)) {
                        if (id == "unspecified") {
                          ref.read(homeProvider.notifier).getUnspecifiedNotes();
                        } else {
                          ref
                              .read(homeProvider.notifier)
                              .getNotes(categoryId: id);
                        }
                      }
                      return false;
                    },
                    child: Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(12),
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => onAddNote(context, ref),
                            icon: const Icon(Icons.add),
                            label: const Text("Add Note"),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...filteredNotes.map((note) {
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      note.title!,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      note.description!,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.blue,
                                          ),
                                          onPressed: () =>
                                              onEditNote(note, context, ref),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () => onDeleteNote(
                                            note.id!,
                                            context,
                                            ref,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          Consumer(
            builder: (context, ref, child) {
              final homeState = ref.watch(homeProvider);
              final id = currentCategory.value;
              if (homeState.notesOfCategory[id] != null &&
                  homeState.notesOfCategory[id]!.isLoading &&
                  homeState.notesOfCategory[id]!.items.isNotEmpty) {
                const Center(child: CircularProgressIndicator.adaptive());
              }
              return SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  void onAddNote(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final description = TextEditingController();
    final result = await showDialog<dynamic>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Note"),
        content: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: "Title"),
            ),

            TextField(
              controller: description,
              decoration: const InputDecoration(labelText: "Description"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, {
              "desc": description.text,
              "title": controller.text,
            }),
            child: const Text("Add"),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      ref
          .read(homeProvider.notifier)
          .addNote(
            result['title'],
            GetIt.I<PrefsRepository>().userId!,
            currentCategory.value,
            result['desc'],
          );
    }
  }

  void onEditNote(Note note, BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: note.title);
    final description = TextEditingController(text: note.description);
    final result = await showDialog<dynamic>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AlertDialog(
            title: const Text("Edit Note"),
            content: Column(
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(labelText: "Title"),
                ),

                TextField(
                  controller: description,
                  decoration: const InputDecoration(labelText: "Description"),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, {
                  "desc": description.text,
                  "title": controller.text,
                }),
                child: const Text("Edit"),
              ),
            ],
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      ref
          .read(homeProvider.notifier)
          .editNote(
            result['title'],
            currentCategory.value,
            note.id!,
            result['desc'],
          );
    }
  }

  void onDeleteNote(String id, BuildContext context, WidgetRef ref) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Are You Sure You Want to Delete? "),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("NO"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, "true"),
            child: const Text("YES"),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      ref.read(homeProvider.notifier).deleteNote(currentCategory.value, id);
    }
  }
}
