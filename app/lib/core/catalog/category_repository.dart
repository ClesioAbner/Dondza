import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'category.dart';

/// Fonte dos temas. Por agora sem backend.
abstract interface class CategoryRepository {
  Future<CategoryCatalog> load();
}

/// Lê os temas de `assets/data/categorias.json`.
class FakeCategoryRepository implements CategoryRepository {
  const FakeCategoryRepository();

  @override
  Future<CategoryCatalog> load() async {
    final raw = await rootBundle.loadString('assets/data/categorias.json');
    return CategoryCatalog.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (_) => const FakeCategoryRepository(),
);

/// Os temas, carregados uma vez.
final categoryCatalogProvider = FutureProvider<CategoryCatalog>(
  (ref) => ref.watch(categoryRepositoryProvider).load(),
);
